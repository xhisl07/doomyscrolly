// Complete theme matching Google Stitch "Serene Tactile" design system
import 'package:flutter/material.dart';

class AppColors {
  // Core surfaces
  static const Color surface = Color(0xFF0F131D);
  static const Color surfaceDim = Color(0xFF0F131D);
  static const Color surfaceBright = Color(0xFF353944);
  static const Color surfaceContainerLowest = Color(0xFF0A0E18);
  static const Color surfaceContainerLow = Color(0xFF171B26);
  static const Color surfaceContainer = Color(0xFF1C1F2A);
  static const Color surfaceContainerHigh = Color(0xFF262A35);
  static const Color surfaceContainerHighest = Color(0xFF313540);
  static const Color surfaceVariant = Color(0xFF313540);

  // On-surface
  static const Color onSurface = Color(0xFFDFE2F1);
  static const Color onSurfaceVariant = Color(0xFFBBCAC0);
  static const Color onBackground = Color(0xFFDFE2F1);

  // Primary - Sage Mint (Restorative)
  static const Color primary = Color(0xFF5AF0B3);
  static const Color onPrimary = Color(0xFF003825);
  static const Color primaryContainer = Color(0xFF34D399);
  static const Color onPrimaryContainer = Color(0xFF00563B);
  static const Color primaryFixed = Color(0xFF68FCBF);
  static const Color primaryFixedDim = Color(0xFF45DFA4);
  static const Color onPrimaryFixed = Color(0xFF002114);
  static const Color onPrimaryFixedVariant = Color(0xFF005137);
  static const Color surfaceTint = Color(0xFF45DFA4);

  // Secondary - Calming Indigo/Lavender
  static const Color secondary = Color(0xFFBDC2FF);
  static const Color onSecondary = Color(0xFF131E8C);
  static const Color secondaryContainer = Color(0xFF2F3AA3);
  static const Color onSecondaryContainer = Color(0xFFA8AFFF);
  static const Color secondaryFixed = Color(0xFFE0E0FF);
  static const Color secondaryFixedDim = Color(0xFFBDC2FF);
  static const Color onSecondaryFixed = Color(0xFF000767);
  static const Color onSecondaryFixedVariant = Color(0xFF2F3AA3);

  // Tertiary - Horizon Sky
  static const Color tertiary = Color(0xFFA7DDFF);
  static const Color onTertiary = Color(0xFF00354A);
  static const Color tertiaryContainer = Color(0xFF50C6FF);
  static const Color onTertiaryContainer = Color(0xFF00506E);
  static const Color tertiaryFixed = Color(0xFFC4E7FF);
  static const Color tertiaryFixedDim = Color(0xFF7BD0FF);
  static const Color onTertiaryFixed = Color(0xFF001E2C);
  static const Color onTertiaryFixedVariant = Color(0xFF004C69);

  // Error
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // Outline
  static const Color outline = Color(0xFF85948B);
  static const Color outlineVariant = Color(0xFF3C4A42);

  // Inverse
  static const Color inverseSurface = Color(0xFFDFE2F1);
  static const Color inverseOnSurface = Color(0xFF2C303B);
  static const Color inversePrimary = Color(0xFF006C4B);

  // Background
  static const Color background = Color(0xFF0F131D);

  // App-specific semantic colors
  static const Color instagramGradientStart = Color(0xFFF59E0B); // amber-500
  static const Color instagramGradientMid = Color(0xFFF43F5E);   // rose-500
  static const Color instagramGradientEnd = Color(0xFFA855F7);   // purple-600
  static const Color youtubeRedStart = Color(0xFFEF4444);        // red-500
  static const Color youtubeRedEnd = Color(0xFFB91C1C);          // red-700
  static const Color tiktokPink = Color(0xFFF43F5E);             // rose-400
  static const Color twitterBlue = Color(0xFF94A3B8);            // slate-400
  static const Color redditOrange = Color(0xFFF97316);           // orange-400
}

class AppTextStyles {
  static const String _fontFamily = 'PlusJakartaSans';

  static TextStyle get displayLg => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 48 / 40,
    letterSpacing: -0.03,
    color: AppColors.onSurface,
  );

  static TextStyle get displayLgMobile => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
    letterSpacing: -0.025,
    color: AppColors.onSurface,
  );

  static TextStyle get headlineLg => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 36 / 28,
    letterSpacing: -0.02,
    color: AppColors.onSurface,
  );

  static TextStyle get headlineMd => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 30 / 22,
    letterSpacing: -0.015,
    color: AppColors.onSurface,
  );

  static TextStyle get headlineSm => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 26 / 18,
    letterSpacing: -0.01,
    color: AppColors.onSurface,
  );

  static TextStyle get bodyLg => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: -0.005,
    color: AppColors.onSurface,
  );

  static TextStyle get bodyMd => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
    letterSpacing: 0,
    color: AppColors.onSurface,
  );

  static TextStyle get bodySm => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
    letterSpacing: 0.01,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get labelLg => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: 0.01,
    color: AppColors.onSurface,
  );

  static TextStyle get labelMd => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.02,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get labelSm => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 14 / 11,
    letterSpacing: 0.04,
    color: AppColors.onSurfaceVariant,
  );

  // Variants with custom colors
  static TextStyle get headlineSmPrimary => headlineSm.copyWith(color: AppColors.primary);
  static TextStyle get headlineSmSecondary => headlineSm.copyWith(color: AppColors.secondary);
  static TextStyle get headlineSmTertiary => headlineSm.copyWith(color: AppColors.tertiary);
  static TextStyle get bodySmOnSurface => bodySm.copyWith(color: AppColors.onSurface);
  static TextStyle get bodySmOnSurfaceVariant => bodySm.copyWith(color: AppColors.onSurfaceVariant);
  static TextStyle get labelLgPrimary => labelLg.copyWith(color: AppColors.primary);
  static TextStyle get labelLgSecondary => labelLg.copyWith(color: AppColors.secondary);
  static TextStyle get labelMdPrimary => labelMd.copyWith(color: AppColors.primary);
  static TextStyle get labelMdSecondary => labelMd.copyWith(color: AppColors.secondary);
  static TextStyle get labelSmPrimary => labelSm.copyWith(color: AppColors.primary);
}

class AppSpacing {
  static const double spaceXs = 4;   // 0.25rem
  static const double spaceSm = 8;   // 0.5rem
  static const double spaceMd = 16;  // 1rem
  static const double spaceLg = 24;  // 1.5rem
  static const double spaceXl = 32;  // 2rem
  static const double gutter = 16;   // 1rem
  static const double margin = 20;   // 1.25rem
}

class AppBorderRadius {
  static const double sm = 8;      // 0.5rem
  // ignore: constant_identifier_names
  static const double DEFAULT = 16; // 1rem
  static const double md = 24;     // 1.5rem
  static const double lg = 32;     // 2rem
  static const double xl = 48;     // 3rem
  static const double full = 9999; // 9999px (pill)
}

class AppShadows {
  static const List<BoxShadow> restingCard = [
    BoxShadow(
      color: Color(0xB3020617), // rgba(2, 6, 23, 0.7)
      blurRadius: 30,
      offset: Offset(0, 10),
      spreadRadius: -10,
    ),
    BoxShadow(
      color: Color(0x14FFFFFF), // rgba(255, 255, 255, 0.08)
      blurRadius: 1,
      offset: Offset(0, -1),
    ),
  ];

  static const List<BoxShadow> pressedCard = [
    BoxShadow(
      color: Color(0x80000000), // rgba(0, 0, 0, 0.5)
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> bioluminescentPrimary = [
    BoxShadow(
      color: Color(0x2E34D399), // rgba(52, 211, 153, 0.18)
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> bioluminescentSecondary = [
    BoxShadow(
      color: Color(0x29818CF8), // rgba(129, 140, 248, 0.16)
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> modalOverlay = [
    BoxShadow(
      color: Color(0x99000000), // rgba(0, 0, 0, 0.6)
      blurRadius: 36,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> floatingButton = [
    BoxShadow(
      color: Color(0x66000000), // rgba(0, 0, 0, 0.4)
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> innerShadow = [
    BoxShadow(
      color: Color(0x40000000), // rgba(0, 0, 0, 0.25)
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> glowPrimary(double opacity) => [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: opacity),
      blurRadius: 24,
      offset: const Offset(0, 0),
      spreadRadius: 0,
    ),
  ];
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        surfaceDim: AppColors.surfaceDim,
        surfaceBright: AppColors.surfaceBright,
        surfaceContainerLowest: AppColors.surfaceContainerLowest,
        surfaceContainerLow: AppColors.surfaceContainerLow,
        surfaceContainer: AppColors.surfaceContainer,
        surfaceContainerHigh: AppColors.surfaceContainerHigh,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        surfaceTint: AppColors.surfaceTint,
        inverseSurface: AppColors.inverseSurface,
        inversePrimary: AppColors.inversePrimary,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: AppTextStyles._fontFamily,
        bodyColor: AppColors.onSurface,
        displayColor: AppColors.onSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
          side: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.full),
          ),
          textStyle: AppTextStyles.labelLg,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.surfaceContainerLowest;
          }
          return AppColors.onSurfaceVariant.withValues(alpha: 0.5);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryContainer;
          }
          return AppColors.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return AppColors.outlineVariant;
        }),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: AppColors.surfaceContainerLowest,
        thumbColor: AppColors.primary,
        overlayColor: AppColors.primary.withValues(alpha: 0.15),
        valueIndicatorColor: AppColors.primary,
        valueIndicatorTextStyle: AppTextStyles.labelSm.copyWith(color: AppColors.onPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerHigh,
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.outline),
        labelStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
      ),
      dividerColor: AppColors.outlineVariant.withValues(alpha: 0.3),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        ),
        titleTextStyle: AppTextStyles.headlineMd,
        contentTextStyle: AppTextStyles.bodyMd,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppBorderRadius.lg)),
        ),
        modalBackgroundColor: Colors.black.withValues(alpha: 0.7),
        constraints: const BoxConstraints(maxWidth: double.infinity),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _TactileThemeExtension(),
      ],
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      colorScheme: const ColorScheme.light(
        surface: Color(0xFFFFFFFF),
        onSurface: Color(0xFF0F131D),
        onSurfaceVariant: Color(0xFF5C6B60),
        primary: Color(0xFF34D399),
        onPrimary: Color(0xFF003825),
        primaryContainer: Color(0xFF68FCBF),
        onPrimaryContainer: Color(0xFF00563B),
        secondary: Color(0xFF2F3AA3),
        onSecondary: Color(0xFFA8AFFF),
        secondaryContainer: Color(0xFFE0E0FF),
        onSecondaryContainer: Color(0xFF2F3AA3),
        tertiary: Color(0xFF50C6FF),
        onTertiary: Color(0xFF00354A),
        tertiaryContainer: Color(0xFFA7DDFF),
        onTertiaryContainer: Color(0xFF00506E),
        error: Color(0xFFBA1A1A),
        onError: Color(0xFFFFFFFF),
        errorContainer: Color(0xFFFFDAD6),
        onErrorContainer: Color(0xFF93000A),
        outline: Color(0xFF738278),
        outlineVariant: Color(0xFFC3D1C6),
        surfaceTint: Color(0xFF34D399),
        inverseSurface: Color(0xFF2C303B),
        inversePrimary: Color(0xFF5AF0B3),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: AppTextStyles._fontFamily,
        bodyColor: const Color(0xFF0F131D),
        displayColor: const Color(0xFF0F131D),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFFFFFFF),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
          side: BorderSide(
            color: const Color(0xFFC3D1C6).withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: const Color(0xFF34D399),
          foregroundColor: const Color(0xFF003825),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.full),
          ),
          textStyle: AppTextStyles.labelLg,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF0F131D);
          }
          return const Color(0xFF5C6B60).withValues(alpha: 0.5);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF68FCBF);
          }
          return const Color(0xFFC3D1C6);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF34D399);
          }
          return const Color(0xFFC3D1C6);
        }),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        activeTrackColor: const Color(0xFF34D399),
        inactiveTrackColor: const Color(0xFFF0F4F1),
        thumbColor: const Color(0xFF34D399),
        overlayColor: const Color(0xFF34D399).withValues(alpha: 0.15),
        valueIndicatorColor: const Color(0xFF34D399),
        valueIndicatorTextStyle: AppTextStyles.labelSm.copyWith(color: const Color(0xFF003825)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF0F4F1),
        hintStyle: AppTextStyles.bodyMd.copyWith(color: const Color(0xFF738278)),
        labelStyle: AppTextStyles.bodyMd.copyWith(color: const Color(0xFF5C6B60)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          borderSide: const BorderSide(color: Color(0xFF34D399), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: const Color(0xFF34D399),
        unselectedItemColor: const Color(0xFF5C6B60),
        type: BottomNavigationBarType.fixed,
      ),
      dividerColor: const Color(0xFFC3D1C6).withValues(alpha: 0.3),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        ),
        titleTextStyle: AppTextStyles.headlineMd,
        contentTextStyle: AppTextStyles.bodyMd,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppBorderRadius.lg)),
        ),
        modalBackgroundColor: Colors.black.withValues(alpha: 0.7),
        constraints: const BoxConstraints(maxWidth: double.infinity),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _TactileThemeExtension(),
      ],
    );
  }
}

class _TactileThemeExtension extends ThemeExtension<_TactileThemeExtension> {
  @override
  _TactileThemeExtension copyWith() => _TactileThemeExtension();

  @override
  _TactileThemeExtension lerp(ThemeExtension<_TactileThemeExtension>? other, double t) => this;
}