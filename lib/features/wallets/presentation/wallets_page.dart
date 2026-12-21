import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/category_icon_registry.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ctrl = context.watch<CatasaController>();
    final hidden = ctrl.profile.hideBalanceMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Dompet & Kategori')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Dompet Aktif',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _AddWalletDialog(),
                ),
                icon: const MsIcon(AppSymbols.add, size: 18),
                label: const Text('Dompet'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final w in ctrl.wallets) ...[
            BentoCard(
              tone: BentoCardTone.surfaceLow,
              padding: const EdgeInsets.all(14),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => _AdjustBalanceDialog(wallet: w),
              ),
              child: Row(
                children: [
                  ExpressiveShapeBadge(
                    shape: CategoryIconRegistry.shapeFor(w.iconKey),
                    color: scheme.primaryContainer,
                    size: 44,
                    child: MsIcon(
                      CategoryIconRegistry.iconFor(w.iconKey),
                      filled: true,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.name, style: theme.textTheme.titleSmall),
                        Text(w.type.label, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatIdr(w.balance, hidden: hidden),
                    style: AppTypography.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kategori Transaksi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _AddCategoryDialog(),
                ),
                icon: const MsIcon(AppSymbols.add, size: 18),
                label: const Text('Kategori'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ctrl.categories.map((c) {
              return Chip(
                avatar: MsIcon(
                  CategoryIconRegistry.iconFor(c.iconKey),
                  size: 16,
                ),
                label: Text(c.name),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _AddWalletDialog extends StatefulWidget {
  const _AddWalletDialog();

  @override
  State<_AddWalletDialog> createState() => _AddWalletDialogState();
}

class _AddWalletDialogState extends State<_AddWalletDialog> {
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController(text: '0');
  WalletType _type = WalletType.ewallet;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Dompet'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Dompet',
              hintText: 'Misal: GoPay, BCA, Tabungan Darurat',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _balanceCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Saldo Awal (Rp)',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: WalletType.values.map((t) {
              return ChoiceChip(
                selected: _type == t,
                label: Text(t.label),
                onSelected: (_) => setState(() => _type = t),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            if (_nameCtrl.text.trim().isEmpty) return;
            await context.read<CatasaController>().addWallet(
                  name: _nameCtrl.text,
                  type: _type,
                  initialBalance: CurrencyFormatter.parseIdr(_balanceCtrl.text),
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}

class _AdjustBalanceDialog extends StatefulWidget {
  const _AdjustBalanceDialog({required this.wallet});

  final WalletModel wallet;

  @override
  State<_AdjustBalanceDialog> createState() => _AdjustBalanceDialogState();
}

class _AdjustBalanceDialogState extends State<_AdjustBalanceDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.wallet.balance.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Sesuaikan Saldo · ${widget.wallet.name}'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(labelText: 'Saldo Baru (Rp)'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            await context.read<CatasaController>().updateWalletBalance(
                  widget.wallet.id,
                  CurrencyFormatter.parseIdr(_ctrl.text),
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _nameCtrl = TextEditingController();
  TransactionType _type = TransactionType.expense;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Kategori'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text('Pengeluaran'),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text('Pemasukan'),
              ),
            ],
            selected: {_type},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Kategori',
              hintText: 'Misal: Hobi, Kucing, Kos...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            if (_nameCtrl.text.trim().isEmpty) return;
            await context.read<CatasaController>().addCategory(
                  name: _nameCtrl.text,
                  type: _type,
                  iconKey: _type == TransactionType.income ? 'bonus' : 'other',
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
