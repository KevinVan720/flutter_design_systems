import 'package:flutter/painting.dart';

/// For `paints..something`: a line the pencil lays in [color], [width] wide.
bool Function(Symbol method, List<dynamic> arguments) laid({
  Color? color,
  double? width,
}) => (method, arguments) {
  if (method != #drawVertices) return false;
  final paint = arguments[2] as Paint;
  return (color == null || paint.color.toARGB32() == color.toARGB32()) &&
      (width == null || (paint.strokeWidth - width).abs() < .01);
};
