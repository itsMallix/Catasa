import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/constants/game_constants.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/theme/theme_provider.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/bento_metric_tile.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/core/widgets/grouped_settings_container.dart';
import 'package:flutter_catasa/features/budgets/presentation/budget_settings_page.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/rewards/presentation/reward_vault_page.dart';
import 'package:flutter_catasa/features/settings/presentation/theme_studio_page.dart';
import 'package:flutter_catasa/features/wallets/presentation/wallets_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  Future<void> _copyToClipboard(
    BuildContext context, {
    required String content,
    required String label,
  }) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke clipboard!')),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Reset Semua Data Catasa?'),
        content: const Text(
          'Semua transaksi, dompet, budget, dan progres gamifikasi lokal akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dlgCtx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<CatasaController>().resetAllData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final themeProvider = context.watch<ThemeProvider>();
    final companion = CompanionCatalog.byId(ctrl.profile.activeCompanionId);
    final habitat = HabitatCatalog.byId(ctrl.profile.activeHabitatId);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Studio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
        children: [
          // Cozy Profile Hero Bento with Spinning Expressive Cookie Companion Medallion
          BentoCard(
            radius: 28,
            tone: BentoCardTone.secondaryContainer,
            child: Row(
              children: [
                ExpressiveShapeBadge(
                  shape: ExpressiveShape.cookie,
                  color: scheme.surface.withValues(alpha: 0.78),
                  size: 76,
                  spin: true,
                  child: PixelCompanionWidget(
                    companionId: companion.id,
                    mood: ctrl.companionMood,
                    size: 56,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ctrl.profile.displayName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Ubah nama panggilan & karakter',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _EditNamesDialog(
                                initialDisplayName: ctrl.profile.displayName,
                                initialCompanionName:
                                    ctrl.profile.effectiveCompanionName,
                                defaultCompanionName: companion.name,
                              ),
                            ),
                            icon: MsIcon(
                              AppSymbols.edit,
                              size: 18,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Lv. ${ctrl.stats.level} · ${GameConstants.levelTitle(ctrl.stats.level)}',
                        style: AppTypography.tabular(
                          theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${ctrl.profile.effectiveCompanionName} · ${habitat.name}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSecondaryContainer
                              .withValues(alpha: 0.85),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick Studio & Vault Bento Pair (Sunburst & Flower expressive icons)
          Row(
            children: [
              Expanded(
                child: BentoMetricTile(
                  label: 'Reward Vault',
                  value: '${ctrl.stats.points} Pts',
                  subtitle: 'Teman, Habitat & Shield',
                  icon: AppSymbols.storefront,
                  shape: ExpressiveShape.sunburst,
                  spinShape: true,
                  iconBackgroundColor: semantic.pointsContainer,
                  iconColor: semantic.points,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RewardVaultPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BentoMetricTile(
                  label: 'Tema & Warna',
                  value: themeProvider.palette.name,
                  subtitle: themeProvider.mode.label,
                  icon: AppSymbols.palette,
                  shape: ExpressiveShape.flower,
                  iconBackgroundColor: scheme.primaryContainer,
                  iconColor: scheme.onPrimaryContainer,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ThemeStudioPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stats Row (Diamond & Arch shapes)
          Row(
            children: [
              Expanded(
                child: BentoMetricTile(
                  label: 'Streak Terbaik',
                  value: '${ctrl.stats.longestHealthyStreak} Hari',
                  icon: AppSymbols.localFireDepartment,
                  shape: ExpressiveShape.diamond,
                  iconBackgroundColor: semantic.surplusContainer,
                  iconColor: semantic.surplus,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BentoMetricTile(
                  label: 'Hari Surplus',
                  value: '${ctrl.stats.totalSurplusDays}',
                  icon: AppSymbols.eco,
                  shape: ExpressiveShape.arch,
                  iconBackgroundColor: scheme.tertiaryContainer,
                  iconColor: scheme.onTertiaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Keuangan & Preferensi',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          GroupedSettingsContainer(
            children: [
              ListTile(
                leading: const MsIcon(AppSymbols.pets),
                title: const Text('Ubah Nama Panggilan & Karakter'),
                subtitle: Text(
                  '${ctrl.profile.displayName} · ${ctrl.profile.effectiveCompanionName}',
                ),
                trailing: const MsIcon(AppSymbols.chevronRight),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => _EditNamesDialog(
                    initialDisplayName: ctrl.profile.displayName,
                    initialCompanionName: ctrl.profile.effectiveCompanionName,
                    defaultCompanionName: companion.name,
                  ),
                ),
              ),
              ListTile(
                leading: const MsIcon(AppSymbols.accountBalanceWallet),
                title: const Text('Dompet & Kategori'),
                subtitle: Text(
                  '${ctrl.wallets.length} dompet · ${ctrl.categories.length} kategori',
                ),
                trailing: const MsIcon(AppSymbols.chevronRight),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletsPage()),
                  );
                },
              ),
              ListTile(
                leading: const MsIcon(AppSymbols.tune),
                title: const Text('Atur Budget 3-Lapis & Gajian'),
                subtitle: Text(
                  'Siklus bulanan mulai tanggal ${ctrl.profile.paydayDay}',
                ),
                trailing: const MsIcon(AppSymbols.chevronRight),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BudgetSettingsPage(),
                    ),
                  );
                },
              ),
              SwitchListTile(
                secondary: const MsIcon(AppSymbols.visibilityOff),
                title: const Text('Mode Privasi Nominal'),
                subtitle: const Text('Sembunyikan angka Rupiah di layar utama'),
                value: ctrl.profile.hideBalanceMode,
                onChanged: (_) => ctrl.toggleHideBalance(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Data & Cadangan Lokal',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          GroupedSettingsContainer(
            children: [
              ListTile(
                leading: const MsIcon(AppSymbols.tableChart),
                title: const Text('Ekspor Transaksi (CSV)'),
                subtitle: const Text(
                  'Salin format CSV siap buka di Excel / Sheets',
                ),
                onTap: () => _copyToClipboard(
                  context,
                  content: ctrl.exportTransactionsCsv(),
                  label: 'CSV transaksi',
                ),
              ),
              ListTile(
                leading: const MsIcon(AppSymbols.dataObject),
                title: const Text('Salin Backup Lengkap (JSON)'),
                subtitle: const Text('Cadangan seluruh data lokal Catasa'),
                onTap: () => _copyToClipboard(
                  context,
                  content: ctrl.exportJsonBackup(),
                  label: 'Backup JSON',
                ),
              ),
              ListTile(
                leading: MsIcon(AppSymbols.restartAlt, color: semantic.danger),
                title: Text(
                  'Reset Semua Data',
                  style: TextStyle(color: semantic.danger),
                ),
                subtitle: const Text('Mulai ulang dari onboarding awal'),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dedicated StatefulWidget dialog so TextEditingControllers are safely disposed
/// in `State.dispose()` AFTER the dialog pop animation completes (zero crash!).
class _EditNamesDialog extends StatefulWidget {
  const _EditNamesDialog({
    required this.initialDisplayName,
    required this.initialCompanionName,
    required this.defaultCompanionName,
  });

  final String initialDisplayName;
  final String initialCompanionName;
  final String defaultCompanionName;

  @override
  State<_EditNamesDialog> createState() => _EditNamesDialogState();
}

class _EditNamesDialogState extends State<_EditNamesDialog> {
  late final TextEditingController _userNameCtrl;
  late final TextEditingController _companionNameCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _userNameCtrl = TextEditingController(text: widget.initialDisplayName);
    _companionNameCtrl =
        TextEditingController(text: widget.initialCompanionName);
  }

  @override
  void dispose() {
    _userNameCtrl.dispose();
    _companionNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final ctrl = context.read<CatasaController>();
    await ctrl.updateDisplayName(_userNameCtrl.text);
    await ctrl.updateCompanionNickname(_companionNameCtrl.text);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _userNameCtrl,
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama Panggilanmu',
              prefixIcon: MsIcon(AppSymbols.person),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _companionNameCtrl,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nama Karakter (${widget.defaultCompanionName})',
              hintText: widget.defaultCompanionName,
              prefixIcon: const MsIcon(AppSymbols.pets),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
