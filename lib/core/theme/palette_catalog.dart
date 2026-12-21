import 'package:material_ui/material_ui.dart';

enum CatasaThemeMode {
  system('system', 'Sistem'),
  light('light', 'Terang'),
  dark('dark', 'Gelap'),
  amoled('amoled', 'AMOLED');

  const CatasaThemeMode(this.id, this.label);
  final String id;
  final String label;

  static CatasaThemeMode fromId(String? id) {
    return CatasaThemeMode.values.firstWhere(
      (e) => e.id == id,
      orElse: () => CatasaThemeMode.system,
    );
  }
}

@immutable
class CatasaPalette {
  const CatasaPalette({
    required this.id,
    required this.name,
    required this.tagline,
    required this.seedColor,
    required this.variant,
    this.isFree = true,
    this.pricePoints = 0,
  });

  final String id;
  final String name;
  final String tagline;
  final Color seedColor;
  final DynamicSchemeVariant variant;
  final bool isFree;
  final int pricePoints;
}

/// Curated cozy color palettes using pure, clean color names.
class PaletteCatalog {
  PaletteCatalog._();

  static const String defaultPaletteId = 'pixel_sage';

  static const List<CatasaPalette> all = [
    CatasaPalette(
      id: 'pixel_sage',
      name: 'Sage',
      tagline: 'Hijau daun lembut yang menenangkan',
      seedColor: Color(0xFF3E6851),
      variant: DynamicSchemeVariant.tonalSpot,
    ),
    CatasaPalette(
      id: 'lineage_teal',
      name: 'Teal',
      tagline: 'Biru-hijau sejuk dan bersih',
      seedColor: Color(0xFF167C80),
      variant: DynamicSchemeVariant.tonalSpot,
    ),
    CatasaPalette(
      id: 'pixel_ocean',
      name: 'Ocean',
      tagline: 'Biru cerah modern yang lapang',
      seedColor: Color(0xFF1B6EF3),
      variant: DynamicSchemeVariant.tonalSpot,
    ),
    CatasaPalette(
      id: 'terracotta',
      name: 'Terracotta',
      tagline: 'Cokelat bata hangat seperti sore hari',
      seedColor: Color(0xFFB85A3A),
      variant: DynamicSchemeVariant.tonalSpot,
    ),
    CatasaPalette(
      id: 'lavender_dusk',
      name: 'Lavender',
      tagline: 'Ungu senja yang lembut dan tenang',
      seedColor: Color(0xFF6750A4),
      variant: DynamicSchemeVariant.tonalSpot,
    ),
    CatasaPalette(
      id: 'monochrome_ink',
      name: 'Monochrome',
      tagline: 'Hitam-putih minimalis kontras tajam',
      seedColor: Color(0xFF2B2B2B),
      variant: DynamicSchemeVariant.monochrome,
    ),
    // Unlockable color palettes in Reward Vault
    CatasaPalette(
      id: 'matcha_zen',
      name: 'Matcha',
      tagline: 'Hijau teh hangat penuh semangat pagi',
      seedColor: Color(0xFF658E3C),
      variant: DynamicSchemeVariant.vibrant,
      isFree: false,
      pricePoints: 80,
    ),
    CatasaPalette(
      id: 'sakura_clay',
      name: 'Sakura',
      tagline: 'Merah muda lembut penuh kehangatan',
      seedColor: Color(0xFFC84B78),
      variant: DynamicSchemeVariant.expressive,
      isFree: false,
      pricePoints: 100,
    ),
    CatasaPalette(
      id: 'cyber_cobalt',
      name: 'Cobalt',
      tagline: 'Biru kobalt segar penuh energi',
      seedColor: Color(0xFF2E5BFF),
      variant: DynamicSchemeVariant.vibrant,
      isFree: false,
      pricePoints: 120,
    ),
    CatasaPalette(
      id: 'amber_gold',
      name: 'Amber',
      tagline: 'Sentuhan kuning keemasan yang hangat',
      seedColor: Color(0xFFC48300),
      variant: DynamicSchemeVariant.fidelity,
      isFree: false,
      pricePoints: 150,
    ),
  ];

  static CatasaPalette byId(String id) {
    return all.firstWhere(
      (p) => p.id == id,
      orElse: () => all.first,
    );
  }
}
