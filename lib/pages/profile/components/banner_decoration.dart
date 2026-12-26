import 'package:material_ui/material_ui.dart';

BoxDecoration bannerDecoration(ColorScheme colorScheme) => BoxDecoration(
  borderRadius: BorderRadius.circular(32),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.55)],
  ),
);
