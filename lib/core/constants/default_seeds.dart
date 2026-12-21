import 'package:flutter_catasa/features/gamification/domain/catasa_models.dart';

/// Default seed data for new Catasa installations (Indonesian-first).
class DefaultSeeds {
  DefaultSeeds._();

  static const List<String> financialGoalOptions = [
    'Bangun Dana Darurat',
    'Kurangi Jajan Impulsif',
    'Nabung Target Impian',
    'Kontrol Pengeluaran Harian',
    'Lunasi Cicilan / Utang',
    'Siapkan Investasi Rutin',
  ];

  static List<WalletModel> starterWallets({
    int cashBalance = 250000,
    int bankBalance = 1500000,
    int ewalletBalance = 350000,
  }) =>
      [
        WalletModel(
          id: 'w_cash',
          name: 'Tunai',
          type: WalletType.cash,
          balance: cashBalance,
          iconKey: 'cash',
        ),
        WalletModel(
          id: 'w_bank',
          name: 'Rekening Bank',
          type: WalletType.bank,
          balance: bankBalance,
          iconKey: 'bank',
        ),
        WalletModel(
          id: 'w_ewallet',
          name: 'E-Wallet',
          type: WalletType.ewallet,
          balance: ewalletBalance,
          iconKey: 'ewallet',
        ),
      ];

  static const List<CategoryModel> defaultCategories = [
    // Expense categories
    CategoryModel(
      id: 'cat_food',
      name: 'Makan & Minum',
      type: TransactionType.expense,
      iconKey: 'food',
    ),
    CategoryModel(
      id: 'cat_coffee',
      name: 'Kopi & Jajan',
      type: TransactionType.expense,
      iconKey: 'coffee',
    ),
    CategoryModel(
      id: 'cat_transport',
      name: 'Transportasi',
      type: TransactionType.expense,
      iconKey: 'transport',
    ),
    CategoryModel(
      id: 'cat_shopping',
      name: 'Belanja',
      type: TransactionType.expense,
      iconKey: 'shopping',
    ),
    CategoryModel(
      id: 'cat_bills',
      name: 'Tagihan',
      type: TransactionType.expense,
      iconKey: 'bills',
    ),
    CategoryModel(
      id: 'cat_fun',
      name: 'Hiburan',
      type: TransactionType.expense,
      iconKey: 'fun',
    ),
    CategoryModel(
      id: 'cat_health',
      name: 'Kesehatan',
      type: TransactionType.expense,
      iconKey: 'health',
    ),
    CategoryModel(
      id: 'cat_edu',
      name: 'Pendidikan',
      type: TransactionType.expense,
      iconKey: 'edu',
    ),
    CategoryModel(
      id: 'cat_other_exp',
      name: 'Lainnya',
      type: TransactionType.expense,
      iconKey: 'other',
    ),
    // Income categories
    CategoryModel(
      id: 'cat_salary',
      name: 'Gaji',
      type: TransactionType.income,
      iconKey: 'salary',
    ),
    CategoryModel(
      id: 'cat_freelance',
      name: 'Freelance',
      type: TransactionType.income,
      iconKey: 'freelance',
    ),
    CategoryModel(
      id: 'cat_bonus',
      name: 'Bonus / Hadiah',
      type: TransactionType.income,
      iconKey: 'bonus',
    ),
    CategoryModel(
      id: 'cat_invest',
      name: 'Investasi',
      type: TransactionType.income,
      iconKey: 'invest',
    ),
    CategoryModel(
      id: 'cat_other_inc',
      name: 'Pemasukan Lain',
      type: TransactionType.income,
      iconKey: 'other',
    ),
    // Transfer / Saving
    CategoryModel(
      id: 'cat_transfer',
      name: 'Transfer Dompet',
      type: TransactionType.transfer,
      iconKey: 'transfer',
    ),
  ];

  static const List<ChallengeItem> defaultChallenges = [
    ChallengeItem(
      id: 'ch_no_coffee',
      title: 'Seduh Sendiri Hari Ini',
      description: 'Tahan beli kopi kekinian di luar, bikin minuman hangat sendiri.',
      kind: ChallengeKind.frugal,
      rewardPoints: 12,
      rewardXp: 15,
    ),
    ChallengeItem(
      id: 'ch_cook_meal',
      title: 'Bawa Bekal / Masak Sendiri',
      description: 'Hemat ongkir & jajan dengan makan masakan rumahan.',
      kind: ChallengeKind.frugal,
      rewardPoints: 15,
      rewardXp: 20,
    ),
    ChallengeItem(
      id: 'ch_zero_impulse',
      title: 'Tunda Checkout 24 Jam',
      description: 'Biarkan barang non-esensial di keranjang belanja tanpa checkout.',
      kind: ChallengeKind.frugal,
      rewardPoints: 18,
      rewardXp: 25,
    ),
    ChallengeItem(
      id: 'rt_night_log',
      title: 'Rekap Pengeluaran Malam',
      description: 'Luangkan 1 menit sebelum tidur memastikan semua transaksi tercatat.',
      kind: ChallengeKind.routine,
      rewardPoints: 8,
      rewardXp: 12,
    ),
    ChallengeItem(
      id: 'rt_check_bills',
      title: 'Cek Tagihan & Langganan',
      description: 'Pastikan listrik, internet, dan langganan aman tanpa denda.',
      kind: ChallengeKind.routine,
      rewardPoints: 10,
      rewardXp: 15,
    ),
    ChallengeItem(
      id: 'rt_emergency_fund',
      title: 'Sisihkan Dana Darurat',
      description: 'Alokasikan sebagian kecil sisa uang ke dompet tabungan.',
      kind: ChallengeKind.routine,
      rewardPoints: 15,
      rewardXp: 20,
    ),
  ];
}
