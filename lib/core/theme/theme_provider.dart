import 'package:flutter_catasa/core/theme/app_theme.dart';
import 'package:flutter_catasa/core/theme/palette_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted theme controller supporting System / Light / Dark / AMOLED
/// plus Material You Dynamic Color & curated Pixel/LineageOS palettes.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    CatasaThemeMode initialMode = CatasaThemeMode.system,
    String initialPaletteId = PaletteCatalog.defaultPaletteId,
    bool initialUseDynamicColor = false,
  })  : _mode = initialMode,
        _paletteId = initialPaletteId,
        _useDynamicColor = initialUseDynamicColor;

  static const _kModeKey = 'catasa_theme_mode';
  static const _kPaletteKey = 'catasa_palette_id';
  static const _kDynamicKey = 'catasa_use_dynamic_color';

  CatasaThemeMode _mode;
  String _paletteId;
  bool _useDynamicColor;

  CatasaThemeMode get mode => _mode;
  String get paletteId => _paletteId;
  bool get useDynamicColor => _useDynamicColor;
  CatasaPalette get palette => PaletteCatalog.byId(_paletteId);
  bool get isAmoled => _mode == CatasaThemeMode.amoled;

  ThemeMode get materialThemeMode {
    switch (_mode) {
      case CatasaThemeMode.system:
        return ThemeMode.system;
      case CatasaThemeMode.light:
        return ThemeMode.light;
      case CatasaThemeMode.dark:
      case CatasaThemeMode.amoled:
        return ThemeMode.dark;
    }
  }

  ThemeData get lightTheme => AppTheme.build(
        palette: palette,
        brightness: Brightness.light,
        isAmoled: false,
        useDynamicColor: _useDynamicColor,
      );

  ThemeData get darkTheme => AppTheme.build(
        palette: palette,
        brightness: Brightness.dark,
        isAmoled: isAmoled,
        useDynamicColor: _useDynamicColor,
      );

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _mode = CatasaThemeMode.fromId(prefs.getString(_kModeKey));
      _paletteId =
          prefs.getString(_kPaletteKey) ?? PaletteCatalog.defaultPaletteId;
      _useDynamicColor = prefs.getBool(_kDynamicKey) ?? false;
      notifyListeners();
    } catch (_) {
      // Keep safe defaults in isolated test environments.
    }
  }

  Future<void> setMode(CatasaThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setPalette(String paletteId) async {
    if (_paletteId == paletteId) return;
    _paletteId = paletteId;
    notifyListeners();
    await _persist();
  }

  Future<void> setUseDynamicColor(bool value) async {
    if (_useDynamicColor == value) return;
    _useDynamicColor = value;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kModeKey, _mode.id);
      await prefs.setString(_kPaletteKey, _paletteId);
      await prefs.setBool(_kDynamicKey, _useDynamicColor);
    } catch (_) {}
  }
}
