import 'package:flutter_catasa/app.dart';
import 'package:flutter_catasa/core/constants/default_seeds.dart';
import 'package:flutter_catasa/core/storage/catasa_storage.dart';
import 'package:flutter_catasa/core/theme/palette_catalog.dart';
import 'package:flutter_catasa/core/theme/theme_provider.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<CatasaController> _createOnboardedController() async {
  final storage = InMemoryCatasaStorage();
  final ctrl = CatasaController(
    storage: storage,
    clock: () => DateTime(2026, 12, 21, 11, 0),
  );
  await ctrl.initialize();
  await ctrl.completeOnboarding(
    displayName: 'Nadia',
    companionId: 'mochi',
    wallets: DefaultSeeds.starterWallets(),
    budgetConfig: const BudgetConfig(
      dailyLimit: 100000,
      weeklyLimit: 700000,
      monthlyLimit: 3000000,
    ),
    paydayDay: 25,
    financialGoals: const ['Kontrol Pengeluaran Harian'],
  );
  return ctrl;
}

void main() {
  testWidgets(
    'Regression #1: Onboarding -> 4-step setup -> Mulai transitions directly to Home without hanging',
    (tester) async {
      final storage = InMemoryCatasaStorage();
      final ctrl = CatasaController(storage: storage);
      final themeProv = ThemeProvider(initialMode: CatasaThemeMode.light);

      await tester.pumpWidget(
        CatasaApp(themeProvider: themeProv, controller: ctrl),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('catasa'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      // Step 1 -> 2 -> 3 -> 4
      expect(find.text('Langkah 1 dari 4'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Raka');
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Langkah 2 dari 4'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Langkah 3 dari 4'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Langkah 4 dari 4'), findsOneWidget);
      await tester.tap(find.text('Mulai Bareng Mochi!'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      // Must smoothly land on Dashboard without getting stuck on Setup!
      expect(find.text('Halo, Raka'), findsOneWidget);
      expect(find.text('Sisa Budget Hari Ini'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Regression #2: Renaming user & companion character succeeds without disposed-controller error',
    (tester) async {
      final ctrl = await _createOnboardedController();
      final themeProv = ThemeProvider(initialMode: CatasaThemeMode.light);

      await tester.pumpWidget(
        CatasaApp(themeProvider: themeProv, controller: ctrl),
      );
      await tester.pump(const Duration(milliseconds: 250));

      // Go to Profil
      await tester.tap(find.text('Profil'));
      await tester.pump(const Duration(milliseconds: 250));

      // Open Edit Names dialog
      await tester.tap(find.text('Ubah Nama Panggilan & Karakter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Ubah Nama'), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Nadia K.');
      await tester.enterText(fields.at(1), 'Mochi Lucu');

      await tester.tap(find.text('Simpan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Nadia K.'), findsOneWidget);
      expect(find.textContaining('Mochi Lucu'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  for (final mode in [
    CatasaThemeMode.light,
    CatasaThemeMode.dark,
    CatasaThemeMode.amoled,
  ]) {
    testWidgets(
      'Main tabs, Theme Studio & Habitat Vault render cleanly on 360dp (${mode.label})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final ctrl = await _createOnboardedController();
        await ctrl.addTransaction(
          type: TransactionType.expense,
          amount: 35000,
          walletId: 'w_cash',
          categoryId: 'cat_food',
          note: 'Nasi padang cozy',
        );

        final themeProv = ThemeProvider(initialMode: mode);

        await tester.pumpWidget(
          CatasaApp(themeProvider: themeProv, controller: ctrl),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // 1) Dashboard (Beranda) + Habitat diorama
        expect(find.text('Halo, Nadia'), findsOneWidget);
        expect(find.text('Kamar Hangat'), findsOneWidget);
        expect(find.text('Sisa Budget Hari Ini'), findsOneWidget);

        // 2) Navigate to Transaksi
        await tester.tap(find.text('Transaksi'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Nasi padang cozy'), findsWidgets);

        // 3) Navigate to Aktivitas (Analitik & Misi)
        await tester.tap(find.text('Aktivitas'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Pengeluaran per Kategori'), findsOneWidget);

        // 4) Navigate to Profil
        await tester.tap(find.text('Profil'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Tema & Warna'), findsOneWidget);
        expect(find.text('Reward Vault'), findsOneWidget);

        // 5) Open Theme Studio (pure color names!)
        await tester.tap(find.text('Tema & Warna'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Warna Sage'), findsOneWidget);
        expect(find.text('Sage'), findsWidgets);
        expect(find.text('Teal'), findsOneWidget);

        // 6) Return & open Reward Vault -> Habitat tab (illustrated dioramas)
        await tester.pageBack();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.tap(find.text('Reward Vault'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('Habitat'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Kedai Kopi Hujan'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );
  }
}
