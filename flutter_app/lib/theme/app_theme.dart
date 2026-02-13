import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class LinkUpColors {
  // ─── Brand Colors ─────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);         // Electric violet
  static const Color primaryLight = Color(0xFF9B95FF);
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color secondary = Color(0xFF00D4AA);        // Teal accent
  static const Color tertiary = Color(0xFFFF6B6B);         // Coral

  // ─── Gradient Stops ───────────────────────────────────────────────────────
  static const Color gradientA = Color(0xFF6C63FF);        // Violet
  static const Color gradientB = Color(0xFFE040FB);        // Magenta
  static const Color gradientC = Color(0xFFFF6B6B);        // Coral
  static const Color gradientD = Color(0xFFFFB347);        // Amber

  // ─── Background System ────────────────────────────────────────────────────
  static const Color bg = Color(0xFF0A0A0F);               // Near black
  static const Color surface = Color(0xFF13131A);          // Dark surface
  static const Color surfaceVariant = Color(0xFF1C1C28);   // Card bg
  static const Color surfaceHigh = Color(0xFF252535);      // Elevated

  // ─── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F0FF);      // Near white with blue tint
  static const Color textSecondary = Color(0xFF8A8AAA);
  static const Color textTertiary = Color(0xFF4A4A6A);

  // ─── Functional ───────────────────────────────────────────────────────────
  static const Color like = Color(0xFFFF4D6D);             // Hot pink-red
  static const Color link = Color(0xFF6C63FF);
  static const Color success = Color(0xFF00D4AA);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF4D6D);
  static const Color divider = Color(0xFF1E1E2E);
  static const Color overlay = Color(0x80000000);

  // ─── Story ring gradient ──────────────────────────────────────────────────
  static const Gradient storyRing = LinearGradient(
    colors: [gradientD, gradientC, gradientB, gradientA],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  static const Gradient logoGradient = LinearGradient(
    colors: [gradientA, gradientB, gradientC],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient actionGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Gradient shimmerGradient = LinearGradient(
    colors: [surfaceVariant, surfaceHigh, surfaceVariant],
    stops: [0.0, 0.5, 1.0],
  );
}

class LinkUpTheme {
  static ThemeData get dark {
    final base = ThemeData.dark();
    final textTheme = GoogleFonts.poppinsTextTheme(base.textTheme);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: LinkUpColors.bg,
      colorScheme: const ColorScheme.dark(
        background: LinkUpColors.bg,
        surface: LinkUpColors.surface,
        primary: LinkUpColors.primary,
        secondary: LinkUpColors.secondary,
        onBackground: LinkUpColors.textPrimary,
        onSurface: LinkUpColors.textPrimary,
        error: LinkUpColors.error,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 14,
        ),
        bodyMedium: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 13,
        ),
        bodySmall: GoogleFonts.poppins(
          color: LinkUpColors.textSecondary,
          fontSize: 12,
        ),
        labelSmall: GoogleFonts.poppins(
          color: LinkUpColors.textTertiary,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LinkUpColors.bg,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: GoogleFonts.poppins(
          color: LinkUpColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: LinkUpColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: LinkUpColors.bg,
        selectedItemColor: LinkUpColors.primary,
        unselectedItemColor: LinkUpColors.textSecondary,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: LinkUpColors.surfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LinkUpColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: GoogleFonts.poppins(color: LinkUpColors.textTertiary, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(
        color: LinkUpColors.divider,
        thickness: 0.5,
      ),
      iconTheme: const IconThemeData(color: LinkUpColors.textPrimary),
    );
  }
}

// ─── Format Utils ─────────────────────────────────────────────────────────────
class Lu {
  static String count(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}K';
    return n.toString();
  }

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 365) return '${(diff.inDays / 365).floor()}y';
    if (diff.inDays >= 30) return '${(diff.inDays / 30).floor()}mo';
    if (diff.inDays >= 7) return '${(diff.inDays / 7).floor()}w';
    if (diff.inDays >= 1) return '${diff.inDays}d';
    if (diff.inHours >= 1) return '${diff.inHours}h';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m';
    return 'now';
  }

  static String formatViews(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M views';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K views';
    return '$n views';
  }
}
