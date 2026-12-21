import 'package:flutter_catasa/core/theme/app_typography.dart';
import 'package:flutter_catasa/core/theme/semantic_colors.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/utils/category_icon_registry.dart';
import 'package:flutter_catasa/core/utils/currency_formatter.dart';
import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_catasa/core/widgets/bento_card.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:flutter_catasa/features/companions/presentation/pixel_companion_widget.dart';
import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';
import 'package:flutter_catasa/features/gamification/presentation/catasa_controller.dart';
import 'package:flutter_catasa/features/transactions/presentation/quick_add_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _searchCtrl = TextEditingController();
  TransactionType? _filterType;
  String? _filterWalletId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.watch<CatasaController>();
    final hidden = ctrl.profile.hideBalanceMode;
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = ctrl.transactions.where((tx) {
      if (_filterType != null && tx.type != _filterType) return false;
      if (_filterWalletId != null &&
          tx.walletId != _filterWalletId &&
          tx.destinationWalletId != _filterWalletId) {
        return false;
      }
      if (query.isNotEmpty) {
        final catName = ctrl.categoryById(tx.categoryId).name.toLowerCase();
        final walName = ctrl.walletById(tx.walletId).name.toLowerCase();
        if (!tx.note.toLowerCase().contains(query) &&
            !catName.contains(query) &&
            !walName.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);

    final grouped = <String, List<TransactionModel>>{};
    for (final tx in filtered) {
      final key = DateCycleHelper.dailyKey(tx.occurredAt);
      grouped.putIfAbsent(key, () => []).add(tx);
    }
    final dayKeys = grouped.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari catatan, kategori, atau dompet...',
                    prefixIcon: const MsIcon(AppSymbols.search),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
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
                      FilterChip(
                        selected: _filterType == null,
                        label: const Text('Semua'),
                        onSelected: (_) => setState(() => _filterType = null),
                      ),
                      const SizedBox(width: 8),
                      for (final type in const [
                        TransactionType.expense,
                        TransactionType.income,
                        TransactionType.transfer,
                      ]) ...[
                        FilterChip(
                          selected: _filterType == type,
                          label: Text(type.label),
                          onSelected: (_) => setState(
                            () => _filterType =
                                _filterType == type ? null : type,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      for (final w in ctrl.wallets) ...[
                        FilterChip(
                          selected: _filterWalletId == w.id,
                          label: Text(w.name),
                          onSelected: (_) => setState(
                            () => _filterWalletId =
                                _filterWalletId == w.id ? null : w.id,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: dayKeys.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExpressiveShapeBadge(
                            shape: ExpressiveShape.cookie,
                            color: scheme.secondaryContainer,
                            size: 96,
                            spin: true,
                            child: PixelCompanionWidget(
                              companionId: ctrl.profile.activeCompanionId,
                              mood: CompanionMood.prima,
                              size: 66,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            query.isEmpty
                                ? 'Belum ada transaksi tercatat'
                                : 'Tidak ada transaksi yang cocok',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Semua pengeluaran dan pemasukanmu akan tersusun rapi per hari di sini.',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: dayKeys.length,
                    itemBuilder: (context, idx) {
                      final key = dayKeys[idx];
                      final items = grouped[key]!;
                      final date = DateCycleHelper.parseDailyKey(key);
                      final net = items.fold<int>(0, (sum, tx) {
                        if (tx.type == TransactionType.income) {
                          return sum + tx.amount;
                        }
                        if (tx.type == TransactionType.expense) {
                          return sum - tx.amount;
                        }
                        return sum;
                      });

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      DateCycleHelper.formatDayHeader(
                                        date,
                                        ctrl.now,
                                      ),
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    CurrencyFormatter.formatIdr(
                                      net,
                                      showSign: true,
                                      hidden: hidden,
                                    ),
                                    style: AppTypography.tabular(
                                      theme.textTheme.labelMedium?.copyWith(
                                        color: net >= 0
                                            ? semantic.surplus
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            BentoCard(
                              tone: BentoCardTone.surfaceLow,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                children: [
                                  for (var i = 0; i < items.length; i++) ...[
                                    if (i > 0)
                                      const Divider(indent: 66, endIndent: 16),
                                    _LedgerRow(
                                      tx: items[i],
                                      hidden: hidden,
                                      onTap: () => showQuickAddTransactionSheet(
                                        context,
                                        existing: items[i],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.tx,
    required this.hidden,
    required this.onTap,
  });

  final TransactionModel tx;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final ctrl = context.read<CatasaController>();
    final cat = ctrl.categoryById(tx.categoryId);
    final wallet = ctrl.walletById(tx.walletId);

    final isIncome = tx.type == TransactionType.income;
    final isTransfer = tx.type == TransactionType.transfer;
    final amountColor = isIncome
        ? semantic.surplus
        : (isTransfer ? scheme.primary : scheme.onSurface);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: ExpressiveShapeBadge(
        shape: CategoryIconRegistry.shapeFor(cat.iconKey),
        color: isIncome
            ? semantic.surplusContainer
            : scheme.secondaryContainer,
        size: 44,
        child: MsIcon(
          CategoryIconRegistry.iconFor(cat.iconKey),
          size: 20,
          filled: true,
          color: isIncome
              ? semantic.onSurplusContainer
              : scheme.onSecondaryContainer,
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              tx.note.isNotEmpty ? tx.note : cat.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (tx.isShielded) ...[
            const SizedBox(width: 6),
            MsIcon(
              AppSymbols.shield,
              size: 14,
              filled: true,
              color: semantic.surplus,
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${cat.name} · ${wallet.name} · ${DateCycleHelper.formatTime(tx.occurredAt)}',
        style: theme.textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        CurrencyFormatter.formatIdr(
          isIncome ? tx.amount : (isTransfer ? tx.amount : -tx.amount),
          showSign: isIncome,
          hidden: hidden,
        ),
        style: AppTypography.tabular(
          theme.textTheme.titleSmall?.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
