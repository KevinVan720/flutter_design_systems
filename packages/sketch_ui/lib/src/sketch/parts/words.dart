/// Helpers for the texts and icons that an app gives to a component.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// [child] with a style for its text: [style], [maxLines], [overflow],
/// [textAlign] and [softWrap] are used where a [Text] sets none of its own.
Widget sketchSlotText(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: child,
);

/// The text of [slot] when it is a [Text], otherwise null. For example,
/// `sketchStringOf(const Text('Save'))` gives `'Save'`.
String? sketchStringOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [icon] with a default size and colour, drawn by hand if Sketch has it.
Widget sketchIconAt(Widget icon, {double? size, Color? color}) =>
    IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: sketchIconSlot(icon),
    );

/// [slot] drawn by hand when it is an [Icon] that Sketch has; any other widget
/// stays as it is.
Widget sketchIconSlot(Widget slot) =>
    slot is Icon && slot is! SketchIcon && slot.icon != null
    ? SketchIcon(
        slot.icon!,
        key: slot.key,
        size: slot.size,
        color: slot.color,
        semanticLabel: slot.semanticLabel,
        textDirection: slot.textDirection,
        applyTextScaling: slot.applyTextScaling,
      )
    : slot;
