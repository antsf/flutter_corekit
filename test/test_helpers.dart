// test/test_helpers.dart
import 'package:flutter/widgets.dart';

TextStyle setFontForTesting(
    {double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing}) {
  return TextStyle(
    fontFamily: 'Inter', // just the name, no actual loading
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
  );
}
