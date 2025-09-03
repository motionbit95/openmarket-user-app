import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // 🎨 Clean E-commerce Color System
  // Primary Brand Colors - Clean Orange Palette
  static const Color primaryColor = Color(0xFFFF6000); // Clean orange - warm and inviting
  static const Color primaryLight = Color(0xFFFFF4F0); // Very light orange tint
  static const Color primaryDark = Color(0xFFE55100); // Deeper orange
  static const Color secondaryColor = Color(0xFFFF8A65); // Lighter orange accent
  static const Color accentColor = Color(0xFF4CAF50); // Green for highlights and success
  
  // Neutral Background System - Clean & Light
  static const Color backgroundColor = Color(0xFFFFFFFE); // Near-white for clean feeling
  static const Color surfaceColor = Colors.white; // Pure white cards
  static const Color cardColor = Colors.white; // Card background
  static const Color surfaceVariant = Color(0xFFFAFAFA); // Very subtle surface variation
  
  // Clean Text Hierarchy
  static const Color textPrimary = Color(0xFF212121); // Soft black for headers
  static const Color textSecondary = Color(0xFF616161); // Medium gray for body
  static const Color textTertiary = Color(0xFF9E9E9E); // Light gray for hints
  static const Color textLight = Color(0xFFE0E0E0); // Very light for disabled
  
  // Semantic UI Colors - Clean & Soft
  static const Color successColor = Color(0xFF4CAF50); // Material green for success
  static const Color errorColor = Color(0xFFE53E3E); // Softer red for errors  
  static const Color warningColor = Color(0xFFFF9800); // Orange for warnings
  static const Color infoColor = Color(0xFF2196F3); // Clean blue for information
  
  // Shopping Colors - Clean Palette
  static const Color saleColor = Color(0xFFE53E3E); // Clean red for sales
  static const Color discountColor = Color(0xFFFF6000); // Primary orange for discounts
  static const Color premiumColor = Color(0xFF9C27B0); // Clean purple for premium
  static const Color newColor = Color(0xFF4CAF50); // Green for new arrivals
  static const Color freeShippingColor = Color(0xFF00BCD4); // Clean cyan for free shipping
  
  // Interactive & UI Elements - Subtle & Clean
  static const Color dividerColor = Color(0xFFEEEEEE); // Very subtle dividers
  static const Color borderColor = Color(0xFFE0E0E0); // Light borders
  static const Color shadowColor = Color(0xFF9E9E9E); // Soft shadows
  static const Color overlayColor = Color(0x80000000); // Modal overlays
  
  // Additional Utility Colors
  static const Color darkColor = Color(0xFF424242); // Dark mode primary
  
  // 📝 Professional Typography System
  // Display Text - For Hero sections and major headings
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
    color: textPrimary,
  );
  
  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.25,
    color: textPrimary,
  );
  
  // Headlines - For section titles and page headers
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
    color: textPrimary,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0.15,
    color: textPrimary,
  );
  
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
    color: textPrimary,
  );
  
  // Titles - For card titles and important content
  static const TextStyle titleLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
    color: textPrimary,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.45,
    letterSpacing: 0.1,
    color: textPrimary,
  );
  
  // Body Text - For general content
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.15,
    color: textSecondary,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0.25,
    color: textSecondary,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.4,
    color: textTertiary,
  );
  
  // Specialized E-commerce Text Styles
  static const TextStyle priceText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: textPrimary,
  );
  
  static const TextStyle salePriceText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: saleColor,
  );
  
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.1,
    color: Colors.white,
  );
  
  // Legacy support (for backward compatibility)
  static const TextStyle headline1 = headlineLarge;
  static const TextStyle headline2 = headlineMedium;
  static const TextStyle headline3 = headlineSmall;
  static const TextStyle bodyText1 = bodyLarge;
  static const TextStyle bodyText2 = bodyMedium;
  static const TextStyle caption = bodySmall;
  static const TextStyle button = buttonText;
  
  // 🎨 Premium E-commerce Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: primaryLight,
      onPrimaryContainer: primaryDark,
      secondary: secondaryColor,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF3F4F6),
      onSecondaryContainer: darkColor,
      tertiary: accentColor,
      onTertiary: Colors.white,
      error: errorColor,
      onError: Colors.white,
      errorContainer: Color(0xFFFEF2F2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: surfaceColor,
      onSurface: textPrimary,
      surfaceContainerHighest: primaryLight,
      onSurfaceVariant: textSecondary,
      outline: borderColor,
      outlineVariant: dividerColor,
      shadow: shadowColor,
      inverseSurface: darkColor,
      onInverseSurface: Colors.white,
      inversePrimary: primaryLight,
    ),
    
    scaffoldBackgroundColor: backgroundColor,
    
    appBarTheme: const AppBarTheme(
      backgroundColor: surfaceColor,
      foregroundColor: textPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.1,
      ),
      shadowColor: Color(0x0A000000),
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    ),
    
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceColor,
      selectedItemColor: primaryColor,
      unselectedItemColor: textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 12,
      selectedLabelStyle: TextStyle(
        fontSize: 12, 
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 11, 
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
      ),
      landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
    ),
    
    cardTheme: const CardThemeData(
      color: cardColor,
      elevation: 0,
      shadowColor: Color(0x0A000000),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: dividerColor, width: 1),
      ),
      margin: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: textLight,
        disabledForegroundColor: Colors.white,
        textStyle: const TextStyle(
          fontSize: 16, 
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        minimumSize: const Size(0, 52),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: const BorderSide(color: borderColor, width: 1.5),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: primaryColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        backgroundColor: surfaceColor,
      ),
    ),
    
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      labelStyle: const TextStyle(color: textSecondary, fontSize: 16),
      hintStyle: const TextStyle(color: textLight, fontSize: 16),
      errorStyle: const TextStyle(color: errorColor, fontSize: 14),
    ),
    
    textTheme: const TextTheme(
      displayLarge: headline1,
      displayMedium: headline2,
      displaySmall: headline3,
      bodyLarge: bodyText1,
      bodyMedium: bodyText2,
      bodySmall: caption,
    ),
  );
  
  // Dark Theme (optional)
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
      surface: Color(0xFF121212),
      error: errorColor,
    ),
  );
}