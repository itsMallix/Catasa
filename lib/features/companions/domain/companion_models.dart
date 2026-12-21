/// Pure-Dart mood states emitted by Catasa's gamification engine.
enum CompanionMood {
  prima('prima', 'Prima'),
  waspada('waspada', 'Waspada'),
  recovery('recovery', 'Mode Pemulihan'),
  surplus('surplus', 'Surplus!'),
  shielded('shielded', 'Terlindungi');

  const CompanionMood(this.id, this.label);
  final String id;
  final String label;
}

class CozyCompanion {
  const CozyCompanion({
    required this.id,
    required this.name,
    required this.species,
    required this.bio,
    this.isStarter = false,
    this.pricePoints = 0,
    this.spriteAssetPrefix,
  });

  final String id;
  final String name;
  final String species;
  final String bio;
  final bool isStarter;
  final int pricePoints;

  /// Optional drop-in PNG sprite prefix (e.g. `assets/sprites/companions/mochi`).
  /// When null, [PixelCompanionWidget] renders the built-in pixel-matrix art.
  final String? spriteAssetPrefix;
}

class CozyHabitat {
  const CozyHabitat({
    required this.id,
    required this.name,
    required this.description,
    this.isStarter = false,
    this.pricePoints = 0,
  });

  final String id;
  final String name;
  final String description;
  final bool isStarter;
  final int pricePoints;
}

class CompanionCatalog {
  CompanionCatalog._();

  static const String defaultCompanionId = 'mochi';

  static const List<CozyCompanion> all = [
    CozyCompanion(
      id: 'mochi',
      name: 'Mochi',
      species: 'Kucing Penjaga Dompet',
      bio: 'Suka tidur siang di dekat celengan dan ikut senang setiap kamu hemat.',
      isStarter: true,
    ),
    CozyCompanion(
      id: 'kobo',
      name: 'Kobo',
      species: 'Rubah Pengatur Budget',
      bio: 'Cermat, hangat, dan jago mengingatkan sebelum belanja impulsif.',
      isStarter: true,
    ),
    CozyCompanion(
      id: 'poko',
      name: 'Poko',
      species: 'Tunas Tabungan',
      bio: 'Tunas kecil yang makin segar setiap hari kamu mencatat dengan tenang.',
      isStarter: true,
    ),
    CozyCompanion(
      id: 'boba',
      name: 'Boba',
      species: 'Beruang Teh Hangat',
      bio: 'Teman santai penikmat teh rumahan biar nggak sering jajan di luar.',
      pricePoints: 120,
    ),
    CozyCompanion(
      id: 'taro',
      name: 'Taro',
      species: 'Burung Hantu Malam',
      bio: 'Setia menemani rekap pengeluaran sebelum tidur dengan tenang.',
      pricePoints: 160,
    ),
    CozyCompanion(
      id: 'kero',
      name: 'Kero',
      species: 'Katak Awan',
      bio: 'Santai banget—percaya rezeki mengalir lancar kalau budget terjaga.',
      pricePoints: 200,
    ),
  ];

  static List<CozyCompanion> get starters =>
      all.where((c) => c.isStarter).toList(growable: false);

  static CozyCompanion byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all.first);
}

class HabitatCatalog {
  HabitatCatalog._();

  static const String defaultHabitatId = 'kamar_hangat';

  static const List<CozyHabitat> all = [
    CozyHabitat(
      id: 'kamar_hangat',
      name: 'Kamar Hangat',
      description: 'Jendela cerah di siang hari, lampu meja lembut saat malam.',
      isStarter: true,
    ),
    CozyHabitat(
      id: 'kedai_kopi',
      name: 'Kedai Kopi Hujan',
      description: 'Rintik hujan pixel tenang di luar kaca jendela hangat.',
      pricePoints: 90,
    ),
    CozyHabitat(
      id: 'taman_piknik',
      name: 'Taman Piknik',
      description: 'Rumput lembut, bunga kecil, dan awan pelan melintas.',
      pricePoints: 130,
    ),
    CozyHabitat(
      id: 'atap_berbintang',
      name: 'Atap Berbintang',
      description: 'Langit senja tenang dengan kunang-kunang dan bulan sabit.',
      pricePoints: 180,
    ),
  ];

  static CozyHabitat byId(String id) =>
      all.firstWhere((h) => h.id == id, orElse: () => all.first);
}

/// Generates empathetic, cozy Indonesian companion dialogue for every state.
class CozyCopyResolver {
  CozyCopyResolver._();

  static String speechFor({
    required CompanionMood mood,
    required String companionName,
    required int remainingDaily,
    required int dailyBudget,
    required bool isRecoveryMode,
    required bool hideBalance,
  }) {
    if (isRecoveryMode || mood == CompanionMood.recovery) {
      return 'Waktunya istirahat sejenak — kita pulihkan pelan-pelan bareng $companionName ya.';
    }
    if (mood == CompanionMood.shielded) {
      return 'Budget Shield aktif! Pengeluaran darurat aman tanpa mengurangi Health-mu.';
    }
    if (mood == CompanionMood.surplus) {
      return 'Keren banget! Disiplin hematmu bikin $companionName ikut melompat senang.';
    }
    if (mood == CompanionMood.waspada) {
      if (remainingDaily < 0) {
        return 'Nggak apa-apa, yuk evaluasi pelan-pelan biar besok makin tenang.';
      }
      return 'Pelan-pelan ya, budget hari ini tinggal sedikit lagi.';
    }
    if (dailyBudget <= 0) {
      return 'Halo! Yuk atur budget harianmu biar kita bisa jaga bareng.';
    }
    if (hideBalance) {
      return 'Hari ini adem, $companionName tetap jaga budget-mu dengan tenang.';
    }
    return 'Hari ini adem banget! Terus jaga ritme hematmu ya.';
  }
}
