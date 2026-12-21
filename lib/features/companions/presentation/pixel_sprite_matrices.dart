import 'package:flutter_catasa/features/companions/domain/companion_models.dart';
import 'package:material_ui/material_ui.dart';

/// Hand-crafted 16x16 cozy pixel art sprite data.
///
/// Rendered on exact integer pixels with `isAntiAlias = false` so every pixel
/// looks sharp and charming on all HiDPI screens. Easily replaced later by
/// drop-in PNG sprites via `CozyCompanion.spriteAssetPrefix`.
class PixelSpriteSpec {
  const PixelSpriteSpec({
    required this.frameA,
    required this.frameB,
    required this.palette,
  });

  final List<String> frameA;
  final List<String> frameB;
  final Map<String, Color> palette;
}

class PixelSpriteMatrices {
  PixelSpriteMatrices._();

  static PixelSpriteSpec forCompanion(String id) {
    switch (id) {
      case 'kobo':
        return _koboFox;
      case 'poko':
        return _pokoSprout;
      case 'boba':
        return _bobaBear;
      case 'taro':
        return _taroOwl;
      case 'kero':
        return _keroFrog;
      case 'mochi':
      default:
        return _mochiCat;
    }
  }

  /// Mood-specific tiny pixel overlay badge (drawn crisply around companion).
  static List<String>? moodOverlay(CompanionMood mood) {
    switch (mood) {
      case CompanionMood.waspada:
        return const [
          '....W...........',
          '...WBW..........',
          '...BBB..........',
          '....B...........',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
        ];
      case CompanionMood.surplus:
        return const [
          '..G..........G..',
          '.GGG........GGG.',
          '..G..........G..',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
        ];
      case CompanionMood.recovery:
        return const [
          '...........ZZZ..',
          '............Z...',
          '...........ZZZ..',
          '........ZZ......',
          '.........Z......',
          '........ZZ......',
          '................',
          '................',
          '................',
          '................',
          '...CCCCCCCCCC...',
          '..CDDDDDDDDDDC..',
          '..CDCCDDCCDDDC..',
          '..CDDDDDDDDDDC..',
          '..CCCCCCCCCCCC..',
          '................',
        ];
      case CompanionMood.shielded:
        return const [
          '................',
          '................',
          '................',
          '................',
          '................',
          '................',
          '...........SSSS.',
          '..........SLLLS.',
          '..........SLSLS.',
          '..........SLLLS.',
          '...........SSS..',
          '............S...',
          '................',
          '................',
          '................',
          '................',
        ];
      case CompanionMood.prima:
        return null;
    }
  }

  static const Map<String, Color> overlayPalette = {
    'B': Color(0xFF69B4F6),
    'W': Color(0xFFEAF6FF),
    'G': Color(0xFFF6CE5E),
    'Z': Color(0xFFBBA8F5),
    'C': Color(0xFF7D6B9E),
    'D': Color(0xFFB5A4D6),
    'S': Color(0xFF3E8E7E),
    'L': Color(0xFFA8E6CF),
  };

  // 1) Mochi — Cozy Cream & Ginger Cat
  static const _mochiCat = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF4A3728), // warm outline
      'C': Color(0xFFFFF2DF), // cream fur
      'M': Color(0xFFEFA96B), // ginger ear/patches
      'P': Color(0xFFF6A7B8), // rosy cheek / inner ear
      'E': Color(0xFF33251B), // eyes
      'S': Color(0xFFE5D2BA), // soft belly shadow
    },
    frameA: [
      '................',
      '................',
      '...OO......OO...',
      '..OMMO....OMMO..',
      '..OMPOOOOOOPMO..',
      '..OCCCCCCCCCCO..',
      '.OCCCCCMMMCCCCO.',
      '.OCCCCCCCCCCCCO.',
      '.OCCECCCCCCECCO.',
      '.OCPCCCPOCCCPCO.',
      '..OCCCCCCCCCCO..',
      '..OCCCCSSCCCCO.O',
      '..OCCCCCCCCCCOO.',
      '...OCCCCCCCCO...',
      '...OOCO..OCOO...',
      '....OO....OO....',
    ],
    frameB: [
      '................',
      '................',
      '................',
      '...OO......OO...',
      '..OMMO....OMMO..',
      '..OMPOOOOOOPMO..',
      '..OCCCCCCCCCCO..',
      '.OCCCCCMMMCCCCO.',
      '.OCCCCCCCCCCCCO.',
      '.OCCECCCCCCECCO.',
      '.OCPCCCPOCCCPCO.',
      '..OCCCCCCCCCCO.O',
      '..OCCCCSSCCCCOO.',
      '...OCCCCCCCCO...',
      '...OOCO..OCOO...',
      '....OO....OO....',
    ],
  );

  // 2) Kobo — Warm Terracotta Fox
  static const _koboFox = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF47271C),
      'F': Color(0xFFE37A48), // fox orange
      'W': Color(0xFFFFF6EB), // white cheeks & tail tip
      'D': Color(0xFFBA562D), // deeper ear/shade
      'E': Color(0xFF2E1A12),
      'P': Color(0xFFF49AA2),
    },
    frameA: [
      '................',
      '..OO........OO..',
      '..ODO......ODO..',
      '..ODFOOOOOOFDO..',
      '..OFFFFFFFFFFO..',
      '.OFFFFFFFFFFFFO.',
      '.OFFFEFFFFEFFFO.',
      '.OWWWFFFFFFWWWO.',
      '..OWWWWEWWWWWO..',
      '...OFFFFFFFFO...',
      '..OFFFWWWWFFFO..',
      '..OFFFWWWWFFFOO.',
      '..OFFFFFFFFFFWO.',
      '...OFFFFFFFFOO..',
      '...OFO....OFO...',
      '...OO......OO...',
    ],
    frameB: [
      '................',
      '................',
      '..OO........OO..',
      '..ODO......ODO..',
      '..ODFOOOOOOFDO..',
      '..OFFFFFFFFFFO..',
      '.OFFFFFFFFFFFFO.',
      '.OFFFEFFFFEFFFO.',
      '.OWWWFFFFFFWWWO.',
      '..OWWWWEWWWWWO..',
      '...OFFFFFFFFO...',
      '..OFFFWWWWFFFOO.',
      '..OFFFFFFFFFFWO.',
      '...OFFFFFFFFOO..',
      '...OFO....OFO...',
      '...OO......OO...',
    ],
  );

  // 3) Poko — Cozy Saving Sprout
  static const _pokoSprout = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF284231),
      'L': Color(0xFF69B578), // leaf green
      'H': Color(0xFFA6E3A1), // light leaf highlight
      'B': Color(0xFFD9F5CE), // soft sprout body
      'E': Color(0xFF213528),
      'P': Color(0xFFF6A5B4),
      'S': Color(0xFFB4DFA8),
    },
    frameA: [
      '.....OOO.OOO....',
      '....OLHLOOLHO...',
      '....OLLOOLLLO...',
      '......OOOO......',
      '.......OO.......',
      '....OOOOOOOO....',
      '...OBBBBBBBBO...',
      '..OBBBBBBBBBBO..',
      '..OBBEBBBBBEBO..',
      '..OBPBBBBBBPBO..',
      '..OBBBBBBBBBBO..',
      '..OBBBSSSSBBBO..',
      '...OBBBBBBBBO...',
      '....OBO..OBO....',
      '....OO....OO....',
      '................',
    ],
    frameB: [
      '................',
      '....OOO...OOO...',
      '...OLHLO.OLHLO..',
      '....OLLOOOLLO...',
      '.......OO.......',
      '....OOOOOOOO....',
      '...OBBBBBBBBO...',
      '..OBBBBBBBBBBO..',
      '..OBBEBBBBBEBO..',
      '..OBPBBBBBBPBO..',
      '..OBBBBBBBBBBO..',
      '..OBBBSSSSBBBO..',
      '...OBBBBBBBBO...',
      '....OBO..OBO....',
      '....OO....OO....',
      '................',
    ],
  );

  // 4) Boba — Cozy Caramel Bear
  static const _bobaBear = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF422C1F),
      'B': Color(0xFFC48A5A),
      'L': Color(0xFFF3D7B7),
      'E': Color(0xFF2B1C14),
      'P': Color(0xFFF29FA8),
    },
    frameA: [
      '................',
      '..OOO......OOO..',
      '.OBLBOOOOOOBLBO.',
      '.OBBBBBBBBBBBBO.',
      '..OBBBBBBBBBBO..',
      '..OBBEBBBBBEBO..',
      '..OBPBBLLBBPBO..',
      '..OBBBBELLBBBO..',
      '...OBBBBBBBBO...',
      '..OBBBLLLLBBBO..',
      '..OBBBLLLLBBBO..',
      '..OBBBBBBBBBBO..',
      '...OBBBBBBBBO...',
      '...OBO....OBO...',
      '...OO......OO...',
      '................',
    ],
    frameB: [
      '................',
      '................',
      '..OOO......OOO..',
      '.OBLBOOOOOOBLBO.',
      '.OBBBBBBBBBBBBO.',
      '..OBBBBBBBBBBO..',
      '..OBBEBBBBBEBO..',
      '..OBPBBLLBBPBO..',
      '..OBBBBELLBBBO..',
      '...OBBBBBBBBO...',
      '..OBBBLLLLBBBO..',
      '..OBBBBBBBBBBO..',
      '...OBBBBBBBBO...',
      '...OBO....OBO...',
      '...OO......OO...',
      '................',
    ],
  );

  // 5) Taro — Cozy Lavender Night Owl
  static const _taroOwl = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF332645),
      'T': Color(0xFF9E87C4),
      'L': Color(0xFFE7DDF7),
      'Y': Color(0xFFF5C563),
      'E': Color(0xFF241B33),
    },
    frameA: [
      '................',
      '...OO......OO...',
      '..OTTOOOOOOTTO..',
      '..OTTTTTTTTTTO..',
      '.OTLLTTTTTTLLTO.',
      '.OTLELTTTTLELTO.',
      '.OTLLTTYYTTLLTO.',
      '.OTTTTTTTTTTTTO.',
      '..OTTLLLLLLTTO..',
      '..OTTLTLTLTTTO..',
      '..OTTLLLLLLTTO..',
      '...OTTTTTTTTO...',
      '....OTTTTTTO....',
      '....OYO..OYO....',
      '................',
      '................',
    ],
    frameB: [
      '................',
      '................',
      '...OO......OO...',
      '..OTTOOOOOOTTO..',
      '..OTTTTTTTTTTO..',
      '.OTLLTTTTTTLLTO.',
      '.OTLELTTTTLELTO.',
      '.OTLLTTYYTTLLTO.',
      '.OTTTTTTTTTTTTO.',
      '..OTTLLLLLLTTO..',
      '..OTTLTLTLTTTO..',
      '...OTTTTTTTTO...',
      '....OTTTTTTO....',
      '....OYO..OYO....',
      '................',
      '................',
    ],
  );

  // 6) Kero — Pastel Sage Cloud Frog
  static const _keroFrog = PixelSpriteSpec(
    palette: {
      'O': Color(0xFF284333),
      'G': Color(0xFF83C59B),
      'L': Color(0xFFDEF5E4),
      'E': Color(0xFF1F3327),
      'P': Color(0xFFF6A8B8),
    },
    frameA: [
      '................',
      '................',
      '...OOO....OOO...',
      '..OGEGOOOOGEGO..',
      '..OGGGGGGGGGGO..',
      '.OGGGGGGGGGGGGO.',
      '.OGPGGGGGGGGPGO.',
      '.OGGGGGOOGGGGGO.',
      '.OGGGGGGGGGGGGO.',
      '..OGGGLLLLGGGO..',
      '..OGGLLLLLLGGO..',
      '..OGGGGGGGGGGO..',
      '...OGGGOOGGGO...',
      '..OO........OO..',
      '................',
      '................',
    ],
    frameB: [
      '................',
      '................',
      '................',
      '...OOO....OOO...',
      '..OGEGOOOOGEGO..',
      '..OGGGGGGGGGGO..',
      '.OGGGGGGGGGGGGO.',
      '.OGPGGGGGGGGPGO.',
      '.OGGGGGOOGGGGGO.',
      '..OGGGLLLLGGGO..',
      '..OGGLLLLLLGGO..',
      '..OGGGGGGGGGGO..',
      '...OGGGOOGGGO...',
      '..OO........OO..',
      '................',
      '................',
    ],
  );
}
