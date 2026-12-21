/// Feature flags for staged delivery of Catasa modules.
class FeatureFlags {
  FeatureFlags._();

  /// Cozy Pixel Art Companion & Bento Habitat (active from MVP).
  static const bool enableCharacterModule = true;

  /// Cloud sync & Saving Squads (planned for Fase 3).
  static const bool enableCloudSync = false;

  /// Home screen widgets & quick OS shortcuts (planned for Fase 4).
  static const bool enableHomeWidgets = false;
}
