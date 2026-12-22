import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// DiaPredict visual design - "Hijau Kesihatan" clinical theme.
//
// Colour is used for meaning, not decoration:
//   Green (primary)      -> main actions, selected navigation, links
//   Teal  (accentTeal)   -> secondary accent only
//   Dark green (accentGreen) -> Approved / Active / Reviewed / No Diabetes
//   Amber (pendingColor) -> Pending Review   (defined in user_labels.dart)
//   Red   (danger)       -> Diabetes result, Entered in Error, destructive
//   Navy / grey          -> normal information
//
// The colour names are the same as before, so every existing screen
// picks up the new design automatically.
class AppColors {
  // surfaces
  static const Color background = Color(0xFFF2F8F4); // very light green-white
  static const Color surface = Color(0xFFFFFFFF); // cards, dialogs, nav bar
  static const Color surfaceLight = Color(0xFFE3F1E8); // avatar circles, tracks
  static const Color border = Color(0xFFDDE8E1); // soft outlines

  // brand
  static const Color primary = Color(0xFF2E7D4F); // Hijau Kesihatan
  static const Color primaryDark = Color(0xFF1F5C3A);
  static const Color accentTeal = Color(0xFF2A8C82); // secondary accent

  // meaning
  static const Color accentGreen = Color(0xFF1B5E20); // success / reviewed
  static const Color danger = Color(0xFFC62828); // diabetes / error

  // text
  static const Color textPrimary = Color(0xFF17301F);
  static const Color textSecondary = Color(0xFF4B6152);
}

// Text sizes used across the app (sp)
//   page title 24-26 | person name 20 | section heading 17
//   field value 16   | field label 13.5 | helper text 13.5
class AppText {
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle fieldLabel = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const TextStyle fieldValue = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  static const TextStyle helper = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.35,
  );
}

class AppTheme {
  // soft shadow for the most important card on a screen
  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x1417301F), // ~8% dark green
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD7EDDF),
        onPrimaryContainer: AppColors.primaryDark,
        secondary: AppColors.accentTeal,
        onSecondary: Colors.white,
        error: AppColors.danger,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.border,
        outlineVariant: AppColors.border,
        surfaceTint: Colors.transparent, // no coloured tint on cards
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    // Inter: clean, professional and very readable
    final inter = GoogleFonts.interTextTheme(base.textTheme);
    final text = inter
        .copyWith(
          headlineSmall: inter.headlineSmall
              ?.copyWith(fontSize: 26, fontWeight: FontWeight.w700),
          titleLarge: inter.titleLarge
              ?.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
          titleMedium: inter.titleMedium
              ?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
          titleSmall: inter.titleSmall
              ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          bodyLarge: inter.bodyLarge
              ?.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
          bodyMedium: inter.bodyMedium
              ?.copyWith(fontSize: 15, fontWeight: FontWeight.w400),
          bodySmall: inter.bodySmall
              ?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w400),
          labelLarge: inter.labelLarge
              ?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          labelMedium: inter.labelMedium
              ?.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
          labelSmall: inter.labelSmall
              ?.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
        )
        .apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );

    final rounded12 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return base.copyWith(
      textTheme: text,

      // page title ~24-26sp, plain background (no coloured bar)
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),

      // white cards with a very light neutral border, no shadow by default
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(
            color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        floatingLabelStyle: const TextStyle(
            color: AppColors.primary, fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        helperStyle: AppText.helper,
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFC7D8CD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),

      // buttons: large touch targets (52 high)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFC7D8CD),
          minimumSize: const Size(64, 52),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          shape: rounded12,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 52),
          side: const BorderSide(color: Color(0xFFC7D8CD)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          shape: rounded12,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 44),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.surface),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? Colors.white
                  : AppColors.textPrimary),
          side: const WidgetStatePropertyAll(
              BorderSide(color: Color(0xFFC7D8CD))),
          shape: WidgetStatePropertyAll(rounded12),
        ),
      ),

      // bottom navigation: blue selected icon + label, small subtle indicator
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: AppColors.primary.withValues(alpha: 0.08),
        indicatorShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
            GoogleFonts.inter(
              fontSize: 13,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textSecondary,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 24,
              color: states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textSecondary,
            )),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600),
        contentTextStyle:
            GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 15),
        behavior: SnackBarBehavior.floating,
        shape: rounded12,
      ),

      // toggles use the primary blue when on
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFF8FA597)),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.surfaceLight),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : const Color(0xFFC7D8CD)),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary),
      ),

      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textSecondary,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),

      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.danger,
        textColor: Colors.white,
      ),

      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.primary),
      dividerTheme:
          const DividerThemeData(color: AppColors.border, thickness: 1),
      iconTheme: const IconThemeData(color: AppColors.textSecondary),
    );
  }

  // older code uses AppTheme.dark, so it also points to this theme
  static ThemeData get dark => light;
}