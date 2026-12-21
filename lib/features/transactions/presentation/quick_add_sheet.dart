import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/category_icon_registry.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/gamification/presentation/recovery_sheets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Opens the cozy <3-second Quick-Add / Edit Transaction bottom sheet.
Future<void> showQuickAddTransactionSheet(
  BuildContext context, {
  TransactionModel? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetCtx) => _QuickAddTransactionSheet(existing: existing),
  );
}

class _QuickAddTransactionSheet extends StatefulWidget {
  const _QuickAddTransactionSheet({this.existing});

  final TransactionModel? existing;

  @override
  State<_QuickAddTransactionSheet> createState() =>
      _QuickAddTransactionSheetState();
}

class _QuickAddTransactionSheetState extends State<_QuickAddTransactionSheet> {
  late TransactionType _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late String _walletId;
  String? _destinationWalletId;
  late String _categoryId;
  late DateTime _occurredAt;
  bool _useBudgetShield = false;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<CatasaController>();
    final ex = widget.existing;
    _type = ex?.type ?? TransactionType.expense;
    _amountCtrl = TextEditingController(
      text: ex != null ? ex.amount.toString() : '',
    );
    _noteCtrl = TextEditingController(text: ex?.note ?? '');
    _walletId = ex?.walletId ?? ctrl.wallets.first.id;
    _destinationWalletId = ex?.destinationWalletId ??
        (ctrl.wallets.length > 1 ? ctrl.wallets[1].id : ctrl.wallets.first.id);
    _categoryId = ex?.categoryId ?? _defaultCategoryFor(_type, ctrl);
    _occurredAt = ex?.occurredAt ?? ctrl.now;
    _useBudgetShield = ex?.isShielded ?? false;
  }

  String _defaultCategoryFor(TransactionType type, CatasaController ctrl) {
    final matching = ctrl.categories.where((c) => c.type == type);
    if (matching.isNotEmpty) return matching.first.id;
    return ctrl.categories.first.id;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addQuickAmount(int delta) {
    HapticFeedback.selectionClick();
    final current = CurrencyFormatter.parseIdr(_amountCtrl.text);
    final next = current + delta;
    setState(() {
      _amountCtrl.text = next.toString();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _occurredAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _occurredAt.hour,
          _occurredAt.minute,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    final amount = CurrencyFormatter.parseIdr(_amountCtrl.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nominal lebih dari Rp 0 ya.')),
      );
      return;
    }

    final ctrl = context.read<CatasaController>();
    var shieldToUse = _useBudgetShield;

    if (!_isEditing &&
        _type == TransactionType.expense &&
        !shieldToUse &&
        ctrl.stats.budgetShieldCount > 0) {
      final preview = ctrl.previewExpenseImpact(
        amount: amount,
        occurredAt: _occurredAt,
        isShielded: false,
      );
      if (preview.triggersLastStandShield) {
        final useShield = await showDialog<bool>(
          context: context,
          builder: (dlgCtx) => AlertDialog(
            title: const Text('Aktifkan Budget Shield?'),
            content: Text(
              'Pengeluaran ini akan membuat Health-mu menyentuh 0 dan masuk Mode Pemulihan. '
              'Kalau ini kebutuhan darurat, kamu bisa pakai 1 Budget Shield (tersedia ${ctrl.stats.budgetShieldCount}x) agar HP tetap aman.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dlgCtx, false),
                child: const Text('Simpan Biasa'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.pop(dlgCtx, true),
                icon: const MsIcon(AppSymbols.shield, size: 18, filled: true),
                label: const Text('Pakai Shield'),
              ),
            ],
          ),
        );
        if (useShield == null) return;
        shieldToUse = useShield;
      }
    }

    setState(() => _saving = true);
    HapticFeedback.lightImpact();

    late final ActionFeedback feedback;
    if (_isEditing) {
      feedback = await ctrl.updateTransaction(
        widget.existing!.copyWith(
          type: _type,
          amount: amount,
          walletId: _walletId,
          destinationWalletId:
              _type == TransactionType.transfer ? _destinationWalletId : null,
          categoryId: _categoryId,
          note: _noteCtrl.text,
          occurredAt: _occurredAt,
        ),
      );
    } else {
      feedback = await ctrl.addTransaction(
        type: _type,
        amount: amount,
        walletId: _walletId,
        destinationWalletId: _destinationWalletId,
        categoryId: _categoryId,
        note: _noteCtrl.text,
        occurredAt: _occurredAt,
        useBudgetShield: shieldToUse,
      );
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    nav.pop();

    messenger.showSnackBar(
      SnackBar(content: Text(feedback.message)),
    );

    if (feedback.enteredRecoveryMode && mounted) {
      await showRecoveryReflectionSheet(context);
    }
  }

  Future<void> _deleteExisting() async {
    final ex = widget.existing;
    if (ex == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Hapus transaksi ini?'),
        content: const Text(
          'Saldo dompet akan dikembalikan dan Health periode aktif otomatis disesuaikan kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dlgCtx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final fb = await context.read<CatasaController>().deleteTransaction(ex.id);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(fb.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final amount = CurrencyFormatter.parseIdr(_amountCtrl.text);
    final filteredCategories = ctrl.categories
        .where((c) => c.type == _type)
        .toList(growable: false);

    final preview = (!_isEditing &&
            _type == TransactionType.expense &&
            amount > 0)
        ? ctrl.previewExpenseImpact(
            amount: amount,
            occurredAt: _occurredAt,
            isShielded: _useBudgetShield,
          )
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit Transaksi' : 'Catat Transaksi',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (_isEditing)
                  IconButton(
                    tooltip: 'Hapus transaksi',
                    onPressed: _deleteExisting,
                    icon: MsIcon(AppSymbols.delete, color: semantic.danger),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Keluar'),
                    icon: MsIcon(AppSymbols.arrowUpward, size: 16),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Masuk'),
                    icon: MsIcon(AppSymbols.arrowDownward, size: 16),
                  ),
                  ButtonSegment(
                    value: TransactionType.transfer,
                    label: Text('Transfer'),
                    icon: MsIcon(AppSymbols.swapHoriz, size: 16),
                  ),
                ],
                selected: {_type},
                showSelectedIcon: false,
                onSelectionChanged: (sel) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _type = sel.first;
                    _categoryId = _defaultCategoryFor(_type, ctrl);
                  });
                },
              ),
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _amountCtrl,
              autofocus: !_isEditing,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.tabular(
                theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: AppTypography.tabular(
                  theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                hintText: '0',
                suffixIcon: amount > 0
                    ? IconButton(
                        onPressed: () => setState(() => _amountCtrl.clear()),
                        icon: const MsIcon(AppSymbols.close, size: 18),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 10),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final preset in const [10000, 20000, 50000, 100000]) ...[
                    ActionChip(
                      label: Text(
                        '+${CurrencyFormatter.formatIdr(preset, compact: true).replaceFirst('Rp ', '')}',
                        style: AppTypography.tabular(theme.textTheme.labelMedium),
                      ),
                      onPressed: () => _addQuickAmount(preset),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

            if (preview != null) ...[
              const SizedBox(height: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: preview.projectedHpDelta < 0
                      ? semantic.dangerContainer
                      : (preview.projectedDaily.usageRatio >= 0.8
                          ? semantic.warningContainer
                          : semantic.surplusContainer),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    MsIcon(
                      preview.projectedHpDelta < 0
                          ? AppSymbols.warning
                          : AppSymbols.checkCircle,
                      size: 18,
                      filled: true,
                      color: preview.projectedHpDelta < 0
                          ? semantic.onDangerContainer
                          : (preview.projectedDaily.usageRatio >= 0.8
                              ? semantic.onWarningContainer
                              : semantic.onSurplusContainer),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        preview.projectedHpDelta < 0
                            ? 'Melewati batas budget (${preview.projectedHpDelta} HP).'
                            : 'Sisa budget harian nanti: ${CurrencyFormatter.formatIdr(preview.projectedDaily.remaining)}',
                        style: AppTypography.tabular(
                          theme.textTheme.labelMedium?.copyWith(
                            color: preview.projectedHpDelta < 0
                                ? semantic.onDangerContainer
                                : (preview.projectedDaily.usageRatio >= 0.8
                                    ? semantic.onWarningContainer
                                    : semantic.onSurplusContainer),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            Text(
              _type == TransactionType.transfer ? 'Dari Dompet' : 'Dompet',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ctrl.wallets.map((w) {
                return ChoiceChip(
                  selected: _walletId == w.id,
                  avatar: MsIcon(
                    CategoryIconRegistry.iconFor(w.iconKey),
                    size: 16,
                  ),
                  label: Text(w.name),
                  onSelected: (_) => setState(() => _walletId = w.id),
                );
              }).toList(),
            ),

            if (_type == TransactionType.transfer && ctrl.wallets.length > 1) ...[
              const SizedBox(height: 12),
              Text(
                'Ke Dompet Tujuan',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ctrl.wallets
                    .where((w) => w.id != _walletId)
                    .map((w) {
                  return ChoiceChip(
                    selected: _destinationWalletId == w.id,
                    avatar: MsIcon(
                      CategoryIconRegistry.iconFor(w.iconKey),
                      size: 16,
                    ),
                    label: Text(w.name),
                    onSelected: (_) =>
                        setState(() => _destinationWalletId = w.id),
                  );
                }).toList(),
              ),
            ],

            if (_type != TransactionType.transfer) ...[
              const SizedBox(height: 14),
              Text(
                'Kategori',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: filteredCategories.map((c) {
                  return ChoiceChip(
                    selected: _categoryId == c.id,
                    avatar: MsIcon(
                      CategoryIconRegistry.iconFor(c.iconKey),
                      size: 16,
                    ),
                    label: Text(c.name),
                    onSelected: (_) => setState(() => _categoryId = c.id),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      hintText: 'Misal: Kopi susu, makan siang...',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonalIcon(
                  onPressed: _pickDate,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const MsIcon(AppSymbols.calendarToday, size: 16),
                  label: Text(
                    DateCycleHelper.isSameDay(_occurredAt, ctrl.now)
                        ? 'Hari Ini'
                        : DateCycleHelper.formatShortDate(_occurredAt),
                  ),
                ),
              ],
            ),

            if (!_isEditing &&
                _type == TransactionType.expense &&
                ctrl.stats.budgetShieldCount > 0) ...[
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                value: _useBudgetShield,
                onChanged: (v) => setState(() => _useBudgetShield = v),
                secondary: MsIcon(
                  AppSymbols.shield,
                  filled: true,
                  color: semantic.surplus,
                ),
                title: Text(
                  'Lindungi dengan Budget Shield (${ctrl.stats.budgetShieldCount}x)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Cocok untuk pengeluaran medis / darurat agar tidak mengurangi HP',
                ),
              ),
            ],

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(
                  _isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
