import 'package:material_ui/material_ui.dart';

/// Official Google Material Symbols Rounded (Variable Font: FILL, wght, GRAD, opsz).
///
/// Codepoints verified directly from `MaterialSymbolsRounded[FILL,GRAD,opsz,wght].codepoints`.
class AppSymbols {
  AppSymbols._();

  static const String _family = 'MaterialSymbolsRounded';

  static const IconData accountBalance = IconData(0xe84f, fontFamily: _family);
  static const IconData accountBalanceWallet = IconData(0xe850, fontFamily: _family);
  static const IconData add = IconData(0xe145, fontFamily: _family);
  static const IconData addCircle = IconData(0xe990, fontFamily: _family);
  static const IconData arrowBack = IconData(0xe5c4, fontFamily: _family);
  static const IconData arrowDownward = IconData(0xe5db, fontFamily: _family);
  static const IconData arrowForward = IconData(0xe5c8, fontFamily: _family);
  static const IconData arrowUpward = IconData(0xe5d8, fontFamily: _family);
  static const IconData autoAwesome = IconData(0xe65f, fontFamily: _family);
  static const IconData autoFixHigh = IconData(0xe663, fontFamily: _family);
  static const IconData batterySaver = IconData(0xefde, fontFamily: _family);
  static const IconData bedtime = IconData(0xf159, fontFamily: _family);
  static const IconData bolt = IconData(0xea0b, fontFamily: _family);
  static const IconData calendarMonth = IconData(0xebcc, fontFamily: _family);
  static const IconData calendarToday = IconData(0xe935, fontFamily: _family);
  static const IconData cardGiftcard = IconData(0xe8f6, fontFamily: _family);
  static const IconData category = IconData(0xe72c, fontFamily: _family);
  static const IconData celebration = IconData(0xea65, fontFamily: _family);
  static const IconData check = IconData(0xe668, fontFamily: _family);
  static const IconData checkCircle = IconData(0xf0be, fontFamily: _family);
  static const IconData chevronRight = IconData(0xe5cc, fontFamily: _family);
  static const IconData close = IconData(0xe5cd, fontFamily: _family);
  static const IconData dataObject = IconData(0xead3, fontFamily: _family);
  static const IconData dateRange = IconData(0xe916, fontFamily: _family);
  static const IconData delete = IconData(0xe92e, fontFamily: _family);
  static const IconData directionsBus = IconData(0xeff6, fontFamily: _family);
  static const IconData donutLarge = IconData(0xe917, fontFamily: _family);
  static const IconData eco = IconData(0xea35, fontFamily: _family);
  static const IconData edit = IconData(0xf097, fontFamily: _family);
  static const IconData editNote = IconData(0xe745, fontFamily: _family);
  static const IconData error = IconData(0xf8b6, fontFamily: _family);
  static const IconData favorite = IconData(0xe87e, fontFamily: _family);
  static const IconData flag = IconData(0xf0c6, fontFamily: _family);
  static const IconData healing = IconData(0xe3f3, fontFamily: _family);
  static const IconData home = IconData(0xe9b2, fontFamily: _family);
  static const IconData insights = IconData(0xf092, fontFamily: _family);
  static const IconData laptopMac = IconData(0xe320, fontFamily: _family);
  static const IconData localCafe = IconData(0xeb44, fontFamily: _family);
  static const IconData localDrink = IconData(0xe544, fontFamily: _family);
  static const IconData localFireDepartment = IconData(0xef55, fontFamily: _family);
  static const IconData lock = IconData(0xe899, fontFamily: _family);
  static const IconData menuBook = IconData(0xea19, fontFamily: _family);
  static const IconData monitoring = IconData(0xf190, fontFamily: _family);
  static const IconData nightsStay = IconData(0xf174, fontFamily: _family);
  static const IconData palette = IconData(0xe40a, fontFamily: _family);
  static const IconData park = IconData(0xea63, fontFamily: _family);
  static const IconData payments = IconData(0xef63, fontFamily: _family);
  static const IconData person = IconData(0xf0d3, fontFamily: _family);
  static const IconData pets = IconData(0xe91d, fontFamily: _family);
  static const IconData radioButtonUnchecked = IconData(0xe836, fontFamily: _family);
  static const IconData receiptLong = IconData(0xef6e, fontFamily: _family);
  static const IconData restartAlt = IconData(0xf053, fontFamily: _family);
  static const IconData restaurant = IconData(0xe56c, fontFamily: _family);
  static const IconData savings = IconData(0xe2eb, fontFamily: _family);
  static const IconData search = IconData(0xef7a, fontFamily: _family);
  static const IconData shield = IconData(0xe9e0, fontFamily: _family);
  static const IconData shoppingBag = IconData(0xf1cc, fontFamily: _family);
  static const IconData smartphone = IconData(0xe7ba, fontFamily: _family);
  static const IconData sportsEsports = IconData(0xea28, fontFamily: _family);
  static const IconData storefront = IconData(0xea12, fontFamily: _family);
  static const IconData swapHoriz = IconData(0xe8d4, fontFamily: _family);
  static const IconData tableChart = IconData(0xe265, fontFamily: _family);
  static const IconData today = IconData(0xe8df, fontFamily: _family);
  static const IconData trendingUp = IconData(0xe8e5, fontFamily: _family);
  static const IconData tune = IconData(0xe429, fontFamily: _family);
  static const IconData verified = IconData(0xef76, fontFamily: _family);
  static const IconData visibility = IconData(0xe8f4, fontFamily: _family);
  static const IconData visibilityOff = IconData(0xe8f5, fontFamily: _family);
  static const IconData wallpaper = IconData(0xe1bc, fontFamily: _family);
  static const IconData warning = IconData(0xf083, fontFamily: _family);
  static const IconData wifiOff = IconData(0xe648, fontFamily: _family);
  static const IconData workspacePremium = IconData(0xe7af, fontFamily: _family);
}

/// Convenience widget for Material Symbols Rounded with crisp variable font axes.
class MsIcon extends StatelessWidget {
  const MsIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.color,
    this.filled = false,
    this.weight = 500,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final bool filled;
  final double weight;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color,
      fill: filled ? 1.0 : 0.0,
      weight: weight,
      grade: 0,
      opticalSize: size.clamp(20.0, 48.0),
    );
  }
}
