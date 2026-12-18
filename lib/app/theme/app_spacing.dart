/// Design-system spacing, corner radii, control heights, and icon dimensions.
abstract final class AppSpacing {
  // 4 dp base spacing scale.
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;

  // Semantic layout spacing.
  static const double pageMargin = s16;
  static const double cardPadding = s16;
  static const double denseCardPadding = s12;
  static const double tapGap = s8;

  // Corner radii.
  static const double radiusCheckbox = 4.0;
  static const double radiusBadge = 6.0;
  static const double radiusControl = 8.0;
  static const double radiusCard = 12.0;
  static const double radiusSheet = 16.0;
  static const double radiusPill = 9999.0;

  // Control & navigation heights.
  static const double minTouchTarget = 48.0;
  static const double buttonHeight = 48.0;
  static const double compactButtonVisualHeight = 40.0;
  static const double inputHeight = 52.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 64.0;
  static const double listTileMinHeight = 64.0;

  // Icon sizes.
  static const double iconSm = 16.0;
  static const double iconMd = 20.0;
  static const double iconLg = 24.0;

  // Elevation level identifiers.
  static const int elevationNone = 0;
  static const int elevationCard = 1;
  static const int elevationMenu = 2;
  static const int elevationModal = 3;
}
