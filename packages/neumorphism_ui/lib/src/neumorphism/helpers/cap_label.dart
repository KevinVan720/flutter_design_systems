// A face's one-line label, centred by its capitals (ui_core's RawCapCenter).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The height of a capital letter in Manrope, as a share of the font size.
const double neumorphicCapHeight = 0.720;

/// Puts the capital letters of [label] in the middle of its height, so that it is centred in a button. Use it once for
/// a line of text, and not for an icon.
Widget neumorphicLabel(Widget label) =>
    RawCapCenter(capHeightFactor: neumorphicCapHeight, child: label);
