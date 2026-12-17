// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';

/// Y0 To-Do App Design System - Editorial Neo-Minimalism.
/// 
/// Provides unified design tokens and themed configurations:
/// - "No-Line" Rule: Soft depth hierarchy via tonal surface contrast rather than borders.
/// - Surface layers stacked for natural visual elevation.
/// - Glassmorphism support for contextual floating toolbars.
/// - RTL-optimized typography scale tailored for Arabic and Latin text.
/// - Ambient light shadows substituting high-contrast drop shadows.
class Y0DesignSystem {
  Y0DesignSystem._();

  // ==================== COLOR SYSTEM ====================
  
  /// Primary botanical green tokens
  static const Color primary = Color(0xFF126D27);
  static const Color primaryContainer = Color(0xFF66BB6A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF004814);
  
  /// Light mode tonal surface hierarchy
  static const Color surface = Color(0xFFFCF9F8);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF6F3F2);
  static const Color surfaceContainer = Color(0xFFF1EDEA);
  static const Color surfaceContainerHigh = Color(0xFFEAE6E3);
  static const Color surfaceContainerHighest = Color(0xFFE5E2E1);
  
  /// Dark mode tonal surface hierarchy
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color surfaceContainerLowestDark = Color(0xFF1E1E1E);
  static const Color surfaceContainerLowDark = Color(0xFF2D2D2D);
  static const Color surfaceContainerDark = Color(0xFF1E1E1E);
  static const Color surfaceContainerHighDark = Color(0xFF252525);
  static const Color surfaceContainerHighestDark = Color(0xFF333333);
  
  /// High-contrast typography tones
  static const Color onSurface = Color(0xFF1C1C1C);
  static const Color onSurfaceVariant = Color(0xFF4A4543);
  static const Color onSurfaceDark = Color(0xFFFFFFFF);
  static const Color onSurfaceVariantDark = Color(0xFFB3B3B3);
  
  /// Semantic priority indicator colors
  /// High matches the solid red used by the priority selector in AddEditTaskScreen (Colors.red.shade700).
  static const Color priorityHigh = Color(0xFFD32F2F);
  static const Color priorityMedium = Color(0xFFFF9800);
  static const Color priorityLow = Color(0xFF4CAF50);
  
  /// Interactive accent colors
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color outlineVariant = Color(0xFFBFCABA);
  
  // ==================== TYPOGRAPHY SYSTEM ====================
  
  /// RTL-optimized editorial typography styles
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57.0,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.2,
    color: onSurface,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.0,
    height: 1.3,
    color: onSurface,
  );
  
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.6,
    color: onSurface,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.4,
    color: onSurfaceVariant,
  );
  
  // ==================== SPACING SYSTEM ====================
  
  /// Standard 8pt spacing tokens
  static const double spacing2 = 8.0;
  static const double spacing3 = 16.0;
  static const double spacing4 = 24.0;
  static const double spacing5 = 32.0;
  static const double spacing6 = 48.0;
  static const double spacing7 = 64.0;
  
  // ==================== CORNER RADIUS SYSTEM ====================
  
  /// Soft curvature corner radii
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;
  static const double radiusXLarge = 32.0;
  
  // ==================== ELEVATION & SHADOWS ====================
  
  /// Ambient natural lighting drop shadows
  static List<BoxShadow> get ambientShadow => [
    BoxShadow(
      color: onSurface.withValues(alpha: 0.04),
      blurRadius: 40.0,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: onSurface.withValues(alpha: 0.06),
      blurRadius: 60.0,
      offset: const Offset(0, 16),
    ),
  ];
  
  /// Elevated floating card shadow
  static List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: onSurface.withValues(alpha: 0.08),
      blurRadius: 50.0,
      offset: const Offset(0, 12),
    ),
  ];
  
  // ==================== GRADIENTS ====================
  
  /// Signature primary action gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryContainer],
  );
  
  /// Translucent glassmorphism background surface
  static Color get glassSurface => surface.withValues(alpha: 0.7);
  
  // ==================== ANIMATION DURATIONS ====================
  
  /// Natural animation duration curves
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // ==================== THEME DATA ====================
  
  /// Configured Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      colorScheme: const ColorScheme.light(
        primary: primary,
        primaryContainer: primaryContainer,
        onPrimary: onPrimary,
        onPrimaryContainer: onPrimaryContainer,
        surface: surface,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outlineVariant: outlineVariant,
      ),
      
      textTheme: const TextTheme(
        displayLarge: displayLarge,
        headlineMedium: headlineMedium,
        bodyLarge: bodyLarge,
        labelMedium: labelMedium,
      ),
      
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        color: surfaceContainerHighest,
        shadowColor: Colors.transparent,
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 2,
          shadowColor: primary.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing4,
            vertical: spacing3,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.hovered)) {
                return onPrimary.withValues(alpha: 0.1);
              }
              return null;
            },
          ),
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide(
            color: outlineVariant.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(
            color: primary,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.all(spacing3),
      ),
    );
  }
  
  /// Configured Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      colorScheme: const ColorScheme.dark(
        primary: primaryContainer,
        primaryContainer: primary,
        onPrimary: onPrimary,
        onPrimaryContainer: onPrimaryContainer,
        surface: surfaceDark,
        surfaceContainerLowest: surfaceContainerLowestDark,
        surfaceContainerLow: surfaceContainerLowDark,
        surfaceContainer: surfaceContainerDark,
        surfaceContainerHigh: surfaceContainerHighDark,
        surfaceContainerHighest: surfaceContainerHighestDark,
        onSurface: onSurfaceDark,
        onSurfaceVariant: onSurfaceVariantDark,
        outlineVariant: outlineVariant,
      ),
      
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 57.0,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.25,
          height: 1.2,
          color: onSurfaceDark,
        ),
        headlineMedium: TextStyle(
          fontSize: 28.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.3,
          color: onSurfaceDark,
        ),
        bodyLarge: TextStyle(
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          height: 1.6,
          color: onSurfaceDark,
        ),
        labelMedium: TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
          height: 1.4,
          color: onSurfaceVariantDark,
        ),
      ),
      
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        color: surfaceContainerHighestDark,
        shadowColor: Colors.transparent,
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: const Color(0xFF00390E),
          elevation: 2,
          shadowColor: primaryContainer.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing4,
            vertical: spacing3,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.hovered)) {
                return onPrimary.withValues(alpha: 0.1);
              }
              return null;
            },
          ),
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLowDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide(
            color: outlineVariant.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(
            color: primaryContainer,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.all(spacing3),
      ),
    );
  }
}

// ==================== EXTENSIONS ====================

/// Design token access convenience extensions on BuildContext.
extension Y0ThemeExtension on BuildContext {
  /// The current active ThemeData.
  ThemeData get theme => Theme.of(this);
  
  /// The current active ColorScheme.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  
  /// The current active TextTheme.
  TextTheme get textTheme => Theme.of(this).textTheme;
  
  /// Whether the active theme is in dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  
  /// Responsive spacing based on screen width.
  double getResponsiveSpacing(double baseSpacing) {
    final screenWidth = MediaQuery.of(this).size.width;
    if (screenWidth < 360) return baseSpacing * 0.8;
    if (screenWidth > 600) return baseSpacing * 1.2;
    return baseSpacing;
  }
  
  /// Responsive font sizing based on screen width.
  double getResponsiveFontSize(double baseFontSize) {
    final screenWidth = MediaQuery.of(this).size.width;
    if (screenWidth < 360) return baseFontSize * 0.9;
    if (screenWidth > 600) return baseFontSize * 1.1;
    return baseFontSize;
  }
}
