import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/constants/default_seeds.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/palette_catalog.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/theme/theme_provider.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:flutter_catasa/features/gamification/domain/budget_calculator.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// 4-Step Cozy Financial Setup Wizard hosted cleanly inside `_CatasaRootGate`.
class FinancialSetupPage extends StatefulWidget {
  const FinancialSetupPage({
    super.key,
    this.onBackToIntro,
  });

  final VoidCallback? onBackToIntro;

  @override
  State<FinancialSetupPage> createState() => _FinancialSetupPageState();
}

class _FinancialSetupPageState extends State<FinancialSetupPage> {
  int _step = 0;

  // Step 1: Name, Starter Companion & Theme
  final _nameCtrl = TextEditingController();
  String _selectedCompanionId = CompanionCatalog.defaultCompanionId;

  // Step 2: Starter Wallets
  final _cashCtrl = TextEditingController(text: '250000');
  final _bankCtrl = TextEditingController(text: '1500000');
  final _ewalletCtrl = TextEditingController(text: '350000');

  // Step 3: Daily, Weekly & Monthly Budgets + Payday
  final _monthlyCtrl = TextEditingController(text: '3000000');
  final _weeklyCtrl = TextEditingController(text: '700000');
  final _dailyCtrl = TextEditingController(text: '100000');
  int _paydayDay = 1;

  // Step 4: Financial Goals
  final Set<String> _selectedGoals = {'Kontrol Pengeluaran Harian'};

  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cashCtrl.dispose();
    _bankCtrl.dispose();
    _ewalletCtrl.dispose();
    _monthlyCtrl.dispose();
    _weeklyCtrl.dispose();
    _dailyCtrl.dispose();
    super.dispose();
  }

  void _applyAutoSplit() {
    HapticFeedback.selectionClick();
    final monthly = CurrencyFormatter.parseIdr(_monthlyCtrl.text);
    final days = DateCycleHelper.daysInMonthlyCycle(
      DateTime.now(),
      paydayDay: _paydayDay,
    );
    final split = BudgetCalculator.smartAutoSplit(
      monthlyBudget: monthly,
      daysInCycle: days,
    );
    setState(() {
      _weeklyCtrl.text = split.weekly.toString();
      _dailyCtrl.text = split.daily.toString();
    });
  }

  Future<void> _finish() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    HapticFeedback.mediumImpact();

    try {
      final controller = context.read<CatasaController>();
      final wallets = DefaultSeeds.starterWallets(
        cashBalance: CurrencyFormatter.parseIdr(_cashCtrl.text),
        bankBalance: CurrencyFormatter.parseIdr(_bankCtrl.text),
        ewalletBalance: CurrencyFormatter.parseIdr(_ewalletCtrl.text),
      );
      final budgetConfig = BudgetConfig(
        dailyLimit:
            CurrencyFormatter.parseIdr(_dailyCtrl.text).clamp(1000, 1000000000),
        weeklyLimit: CurrencyFormatter.parseIdr(_weeklyCtrl.text)
            .clamp(1000, 1000000000),
        monthlyLimit: CurrencyFormatter.parseIdr(_monthlyCtrl.text)
            .clamp(1000, 1000000000),
      );

      await controller.completeOnboarding(
        displayName: _nameCtrl.text.trim().isEmpty
            ? 'Teman Catasa'
            : _nameCtrl.text.trim(),
        companionId: _selectedCompanionId,
        wallets: wallets,
        budgetConfig: budgetConfig,
        paydayDay: _paydayDay,
        financialGoals: _selectedGoals.toList(),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final companion = CompanionCatalog.byId(_selectedCompanionId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (_step > 0) {
              setState(() => _step -= 1);
            } else {
              widget.onBackToIntro?.call();
            }
          },
          icon: const MsIcon(AppSymbols.arrowBack),
        ),
        title: Text('Langkah ${_step + 1} dari 4'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: ExpressiveWavyProgressBar(
              value: (_step + 1) / 4,
              color: scheme.primary,
              height: 10,
              showThumb: false,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: SingleChildScrollView(
                  key: ValueKey(_step),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: switch (_step) {
                    0 => _buildStep1IdentityAndTheme(context),
                    1 => _buildStep2Wallets(context),
                    2 => _buildStep3Budgets(context),
                    _ => _buildStep4Goals(context),
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submitting
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          if (_step < 3) {
                            setState(() => _step += 1);
                          } else {
                            _finish();
                          }
                        },
                  child: Text(
                    _submitting
                        ? 'Menyiapkan rumahmu...'
                        : (_step < 3
                            ? 'Lanjut'
                            : 'Mulai Bareng ${companion.name}!'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1IdentityAndTheme(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final freePalettes =
        PaletteCatalog.all.where((p) => p.isFree).toList(growable: false);
    const starterShapes = [
      ExpressiveShape.cookie,
      ExpressiveShape.sunburst,
      ExpressiveShape.clover,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kenalan dulu yuk!',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pilih panggilanmu, teman pixel yang akan menemani, dan warna favoritmu.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama Panggilan',
            hintText: 'Misal: Raka, Nadia, Budi...',
            prefixIcon: MsIcon(AppSymbols.person),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Pilih Cozy Companion Starter',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < CompanionCatalog.starters.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _buildStarterCompanionTile(
                  context,
                  CompanionCatalog.starters[i],
                  starterShapes[i % starterShapes.length],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        BentoCard(
          tone: BentoCardTone.surface,
          padding: const EdgeInsets.all(14),
          radius: 18,
          child: Row(
            children: [
              MsIcon(
                AppSymbols.autoAwesome,
                size: 18,
                filled: true,
                color: scheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  CompanionCatalog.byId(_selectedCompanionId).bio,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Mode & Warna Tema',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<CatasaThemeMode>(
            segments: const [
              ButtonSegment(value: CatasaThemeMode.system, label: Text('Sistem')),
              ButtonSegment(value: CatasaThemeMode.light, label: Text('Terang')),
              ButtonSegment(value: CatasaThemeMode.dark, label: Text('Gelap')),
              ButtonSegment(value: CatasaThemeMode.amoled, label: Text('AMOLED')),
            ],
            selected: {themeProvider.mode},
            showSelectedIcon: false,
            onSelectionChanged: (sel) => themeProvider.setMode(sel.first),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: freePalettes.map((p) {
            final selected = themeProvider.paletteId == p.id;
            return ChoiceChip(
              selected: selected,
              onSelected: (_) => themeProvider.setPalette(p.id),
              avatar: ConicPaletteSwatch(
                seedColor: p.seedColor,
                variant: p.variant,
                brightness: scheme.brightness,
                size: 20,
              ),
              label: Text(p.name),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStarterCompanionTile(
    BuildContext context,
    CozyCompanion companion,
    ExpressiveShape shape,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _selectedCompanionId == companion.id;

    return BentoCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      tone: selected
          ? BentoCardTone.primaryContainer
          : BentoCardTone.surfaceLow,
      borderColor: selected ? scheme.primary : null,
      onTap: () => setState(() => _selectedCompanionId = companion.id),
      child: Column(
        children: [
          ExpressiveShapeBadge(
            shape: shape,
            color: selected
                ? scheme.surface.withValues(alpha: 0.72)
                : scheme.surfaceContainerHigh,
            size: 64,
            spin: selected,
            spinDuration: const Duration(seconds: 20),
            child: PixelCompanionWidget(
              companionId: companion.id,
              mood: selected ? CompanionMood.surplus : CompanionMood.prima,
              size: 48,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            companion.name,
            style: theme.textTheme.titleSmall?.copyWith(
              color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Wallets(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = CurrencyFormatter.parseIdr(_cashCtrl.text) +
        CurrencyFormatter.parseIdr(_bankCtrl.text) +
        CurrencyFormatter.parseIdr(_ewalletCtrl.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Atur dompet awalmu',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan perkiraan saldo saat ini. Bisa diubah atau ditambah dompet baru kapan saja.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        BentoCard(
          tone: BentoCardTone.primaryContainer,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              ExpressiveShapeBadge(
                shape: ExpressiveShape.diamond,
                color: scheme.surface.withValues(alpha: 0.65),
                size: 46,
                child: MsIcon(
                  AppSymbols.accountBalanceWallet,
                  filled: true,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Saldo Awal',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatIdr(total),
                        style: AppTypography.tabular(
                          theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildAmountInput(
          controller: _cashCtrl,
          label: 'Dompet Tunai (Rp)',
          icon: AppSymbols.accountBalanceWallet,
        ),
        const SizedBox(height: 12),
        _buildAmountInput(
          controller: _bankCtrl,
          label: 'Rekening Bank (Rp)',
          icon: AppSymbols.accountBalance,
        ),
        const SizedBox(height: 12),
        _buildAmountInput(
          controller: _ewalletCtrl,
          label: 'E-Wallet (Rp)',
          icon: AppSymbols.smartphone,
        ),
      ],
    );
  }

  Widget _buildStep3Budgets(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tentukan budget 3-lapis',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Hemat di bawah budget memberimu Catasa Points & XP. Overbudget mengurangi Health secara proporsional.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _buildAmountInput(
          controller: _monthlyCtrl,
          label: 'Budget Bulanan (Rp)',
          icon: AppSymbols.calendarMonth,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: _applyAutoSplit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
            ),
            icon: const MsIcon(AppSymbols.autoFixHigh, size: 18),
            label: const Text('Hitung Otomatis Mingguan & Harian'),
          ),
        ),
        const SizedBox(height: 12),
        _buildAmountInput(
          controller: _weeklyCtrl,
          label: 'Budget Mingguan (Rp)',
          icon: AppSymbols.dateRange,
        ),
        const SizedBox(height: 12),
        _buildAmountInput(
          controller: _dailyCtrl,
          label: 'Budget Harian (Rp)',
          icon: AppSymbols.today,
        ),
        const SizedBox(height: 18),
        BentoCard(
          tone: BentoCardTone.surfaceLow,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tanggal Mulai Siklus Bulanan (Gajian)',
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tgl $_paydayDay',
                    style: AppTypography.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              Slider(
                min: 1,
                max: 31,
                divisions: 30,
                value: _paydayDay.toDouble(),
                label: 'Tanggal $_paydayDay',
                onChanged: (v) => setState(() => _paydayDay = v.round()),
              ),
              Text(
                'Jika bulan lebih pendek (misal Februari), siklus otomatis menyesuaikan ke hari terakhir bulan.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep4Goals(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final companion = CompanionCatalog.byId(_selectedCompanionId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Apa fokus keuanganmu?',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pilih satu atau lebih tujuan supaya Catasa bisa menyiapkan misi hemat yang pas buatmu.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: DefaultSeeds.financialGoalOptions.map((goal) {
            final selected = _selectedGoals.contains(goal);
            return FilterChip(
              selected: selected,
              label: Text(goal),
              onSelected: (val) {
                setState(() {
                  if (val) {
                    _selectedGoals.add(goal);
                  } else if (_selectedGoals.length > 1) {
                    _selectedGoals.remove(goal);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        BentoCard(
          tone: BentoCardTone.secondaryContainer,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              ExpressiveShapeBadge(
                shape: ExpressiveShape.sunburst,
                color: scheme.surface.withValues(alpha: 0.78),
                size: 76,
                spin: true,
                child: PixelCompanionWidget(
                  companionId: companion.id,
                  mood: CompanionMood.surplus,
                  size: 56,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Starter Pack Siap!',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '100 HP · Level 1 · 1x Budget Shield gratis bersama ${companion.name}.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.surplusContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Budget Harian: ${CurrencyFormatter.formatIdr(CurrencyFormatter.parseIdr(_dailyCtrl.text))}',
                        style: AppTypography.tabular(
                          theme.textTheme.labelSmall?.copyWith(
                            color: semantic.onSurplusContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: MsIcon(icon),
        suffixText: CurrencyFormatter.formatIdr(
          CurrencyFormatter.parseIdr(controller.text),
          compact: true,
        ),
      ),
    );
  }
}
