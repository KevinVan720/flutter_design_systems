/// Gives a label or an icon the style of its component.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// The text of [child], for a screen reader; null when it isn't a text or an
/// icon.
String? expressiveChildText(Widget? child) => switch (child) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  ExpressiveIcon(:final semanticLabel) => semanticLabel,
  Icon(:final semanticLabel) => semanticLabel,
  _ => null,
};

/// [child] with the text style of its component. What a `Text` sets itself
/// stays.
Widget expressiveTextChild(
  Widget child, {
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
  Color? selectionColor,
}) {
  if (child is Text) {
    final merged = style == null ? child.style : style.merge(child.style);
    final span = child.textSpan;
    return span == null
        ? Text(
            child.data!,
            key: child.key,
            style: merged,
            strutStyle: child.strutStyle ?? strutStyle,
            textAlign: child.textAlign ?? textAlign,
            textDirection: child.textDirection ?? textDirection,
            locale: child.locale,
            softWrap: child.softWrap ?? softWrap,
            overflow: child.overflow ?? overflow,
            textScaler: child.textScaler ?? textScaler,
            maxLines: child.maxLines ?? maxLines,
            semanticsLabel: child.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: child.semanticsIdentifier,
            textWidthBasis: child.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
            selectionColor: child.selectionColor ?? selectionColor,
          )
        : Text.rich(
            span,
            key: child.key,
            style: merged,
            strutStyle: child.strutStyle ?? strutStyle,
            textAlign: child.textAlign ?? textAlign,
            textDirection: child.textDirection ?? textDirection,
            locale: child.locale,
            softWrap: child.softWrap ?? softWrap,
            overflow: child.overflow ?? overflow,
            textScaler: child.textScaler ?? textScaler,
            maxLines: child.maxLines ?? maxLines,
            semanticsLabel: child.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: child.semanticsIdentifier,
            textWidthBasis: child.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
            selectionColor: child.selectionColor ?? selectionColor,
          );
  }
  final defaults = DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    child: child,
  );
  return semanticsLabel == null
      ? defaults
      : Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(child: defaults),
        );
}

/// [child] with the size and the colour that its component gives to icons. What
/// an [Icon] sets itself stays.
Widget expressiveIconChild(
  Widget child, {
  bool selected = false,
  double? size,
  Color? color,
  double? weight,
  double? grade,
  double? opticalSize,
  String? semanticLabel,
}) => switch (child) {
  ExpressiveIcon() => ExpressiveIcon(
    child.icon,
    key: child.key,
    selected: child.selected || selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  Icon(:final icon?, fill: null) => ExpressiveIcon(
    icon,
    key: child.key,
    selected: selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(child, size, color, weight, grade, opticalSize, semanticLabel),
};

/// [child] as [expressiveIconChild] does it, but an [Icon] stays a plain one.
Widget expressivePlainIconChild(
  Widget child, {
  double? size,
  double? fill,
  double? weight,
  double? grade,
  double? opticalSize,
  Color? color,
  List<Shadow>? shadows,
  String? semanticLabel,
  TextDirection? textDirection,
  bool? applyTextScaling,
}) => switch (child) {
  Icon() => Icon(
    child.icon,
    key: child.key,
    size: child.size ?? size,
    fill: child.fill ?? fill,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    color: child.color ?? color,
    shadows: child.shadows ?? shadows,
    semanticLabel: child.semanticLabel ?? semanticLabel,
    textDirection: child.textDirection ?? textDirection,
    applyTextScaling: child.applyTextScaling ?? applyTextScaling,
    blendMode: child.blendMode,
    fontWeight: child.fontWeight,
  ),
  ExpressiveIcon() => ExpressiveIcon(
    child.icon,
    key: child.key,
    selected: child.selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(child, size, color, weight, grade, opticalSize, semanticLabel),
};

Widget _themed(
  Widget child,
  double? size,
  Color? color,
  double? weight,
  double? grade,
  double? opticalSize,
  String? semanticLabel,
) {
  final themed = IconTheme.merge(
    data: IconThemeData(
      size: size,
      color: color,
      weight: weight,
      grade: grade,
      opticalSize: opticalSize,
    ),
    child: child,
  );
  return semanticLabel == null
      ? themed
      : Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(child: themed),
        );
}
