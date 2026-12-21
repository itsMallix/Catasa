import 'package:flutter_catasa/core/theme/theme_provider.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:flutter_catasa/features/dashboard/presentation/main_shell_page.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/onboarding/presentation/financial_setup_page.dart';
import 'package:flutter_catasa/features/onboarding/presentation/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CatasaApp extends StatelessWidget {
  const CatasaApp({
    super.key,
    this.themeProvider,
    this.controller,
  });

  final ThemeProvider? themeProvider;
  final CatasaController? controller;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => (themeProvider ?? ThemeProvider())..load(),
        ),
        ChangeNotifierProvider<CatasaController>(
          create: (_) => (controller ?? CatasaController())..initialize(),
        ),
      ],
      child: Consumer2<ThemeProvider, CatasaController>(
        builder: (context, themeProv, ctrl, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Catasa',
            themeMode: themeProv.materialThemeMode,
            theme: themeProv.lightTheme,
            darkTheme: themeProv.darkTheme,
            themeAnimationDuration: const Duration(milliseconds: 300),
            themeAnimationCurve: Curves.easeOutCubic,
            home: _CatasaRootGate(controller: ctrl),
          );
        },
      ),
    );
  }
}

class _CatasaRootGate extends StatefulWidget {
  const _CatasaRootGate({required this.controller});

  final CatasaController controller;

  @override
  State<_CatasaRootGate> createState() => _CatasaRootGateState();
}

class _CatasaRootGateState extends State<_CatasaRootGate> {
  bool _inSetupWizard = false;

  @override
  void didUpdateWidget(covariant _CatasaRootGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset wizard stage cleanly if user resets all data later.
    if (!widget.controller.profile.isOnboarded &&
        oldWidget.controller.profile.isOnboarded) {
      _inSetupWizard = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    if (!ctrl.isInitialized) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExpressiveShapeBadge(
                shape: ExpressiveShape.cookie,
                color: scheme.primaryContainer,
                size: 112,
                spin: true,
                spinDuration: const Duration(seconds: 18),
                child: const PixelCompanionWidget(
                  companionId: CompanionCatalog.defaultCompanionId,
                  mood: CompanionMood.prima,
                  size: 76,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'catasa',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final Widget child;
    if (ctrl.profile.isOnboarded) {
      child = const MainShellPage(key: ValueKey('main_shell'));
    } else if (_inSetupWizard) {
      child = FinancialSetupPage(
        key: const ValueKey('financial_setup'),
        onBackToIntro: () => setState(() => _inSetupWizard = false),
      );
    } else {
      child = OnboardingPage(
        key: const ValueKey('onboarding'),
        onStartSetup: () => setState(() => _inSetupWizard = true),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
            child: widget,
          ),
        );
      },
      child: child,
    );
  }
}
