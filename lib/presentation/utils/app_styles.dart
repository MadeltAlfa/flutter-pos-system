import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AppStyles {
  // Colors
  static const Color primaryColor = Color(0xFF4C51BF); // Indigo
  static const Color secondaryColor = Color(0xFF6B7280); // Gray
  static const Color successColor = Color(0xFF10B981); // Green
  static const Color dangerColor = Color(0xFFEF4444); // Red
  static const Color infoColor = Color(0xFF3B82F6); // Blue
  static const Color warningColor = Color(0xFFF59E0B); // Yellow
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // Vertical Spacing Widgets
  static const Widget verticalSpacingXs = SizedBox(height: spacingXs);
  static const Widget verticalSpacingSm = SizedBox(height: spacingSm);
  static const Widget verticalSpacingMd = SizedBox(height: spacingMd);
  static const Widget verticalSpacingLg = SizedBox(height: spacingLg);
  static const Widget verticalSpacingXl = SizedBox(height: spacingXl);

  // Horizontal Spacing Widgets
  static const Widget horizontalSpacingXs = SizedBox(width: spacingXs);
  static const Widget horizontalSpacingSm = SizedBox(width: spacingSm);
  static const Widget horizontalSpacingMd = SizedBox(width: spacingMd);
  static const Widget horizontalSpacingLg = SizedBox(width: spacingLg);
  static const Widget horizontalSpacingXl = SizedBox(width: spacingXl);

  // Text Styles
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: gray900,
  );
  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: gray800,
  );
  static const TextStyle headline3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: gray700,
  );
  static const TextStyle subtitle1 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: gray600,
  );
  static const TextStyle subtitle2 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: gray500,
  );
  static const TextStyle bodyText1 = TextStyle(fontSize: 16, color: gray700);
  static const TextStyle bodyText2 = TextStyle(fontSize: 14, color: gray600);
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  static const TextStyle errorText = TextStyle(
    fontSize: 14,
    color: dangerColor,
    fontWeight: FontWeight.w500,
  );

  // Box Decorations
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(spacingSm),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  // Card Shape
  static const RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(spacingSm)),
  );

  // Elevation
  static const double elevationXs = 1.0;
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;

  // Input Field Decoration
  static InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: gray100,
    contentPadding: const EdgeInsets.symmetric(
      vertical: spacingSm,
      horizontal: spacingMd,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(spacingSm),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(spacingSm),
      borderSide: BorderSide(color: gray300, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(spacingSm),
      borderSide: const BorderSide(color: primaryColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(spacingSm),
      borderSide: const BorderSide(color: dangerColor, width: 2),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(spacingSm),
      borderSide: const BorderSide(color: dangerColor, width: 2),
    ),
    labelStyle: bodyText2.copyWith(color: gray500),
    hintStyle: bodyText2.copyWith(color: gray400),
  );

  // Button Styles
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    padding: const EdgeInsets.symmetric(
      horizontal: spacingLg,
      vertical: spacingMd,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spacingSm),
    ),
    textStyle: buttonText,
    elevation: 2,
    foregroundColor: Colors.white, // Warna teks pada tombol
  );

  static ButtonStyle secondaryButton = ElevatedButton.styleFrom(
    backgroundColor: gray200,
    foregroundColor: gray800,
    padding: const EdgeInsets.symmetric(
      horizontal: spacingLg,
      vertical: spacingMd,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spacingSm),
    ),
    textStyle: buttonText.copyWith(color: gray800),
    elevation: 2,
  );

  // Fl_Chart Defaults
  static FlGridData defaultGridData = FlGridData(
    show: true,
    drawVerticalLine: false,
    horizontalInterval: 1,
    getDrawingHorizontalLine: (value) =>
        FlLine(color: gray200, strokeWidth: 0.5),
  );
  static FlTitlesData defaultTitlesData = FlTitlesData(
    show: true,
    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 30,
        interval: 1,
        getTitlesWidget: (value, meta) => Text(
          value.toInt().toString(),
          style: bodyText2.copyWith(color: gray600),
        ),
      ),
    ),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 40,
        interval: 1,
        getTitlesWidget: (value, meta) => Text(
          value.toInt().toString(),
          style: bodyText2.copyWith(color: gray600),
        ),
      ),
    ),
  );
  static FlBorderData defaultBorderData = FlBorderData(
    show: true,
    border: Border.all(color: gray300, width: 1),
  );
}
