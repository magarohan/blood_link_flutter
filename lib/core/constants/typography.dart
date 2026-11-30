import 'package:material_ui/material_ui.dart';

class FontSize {
  static const double kS10 = 10.0;
  static const double kS12 = 12.0;
  static const double kS14 = 14.0;
  static const double kS16 = 16.0;
  static const double kS18 = 18.0;
  static const double kS20 = 20.0;
  static const double kS24 = 24.0;
}

TextStyle customTextStyle({
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  double? textHeight,
}) {
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: textHeight,
  );
}
