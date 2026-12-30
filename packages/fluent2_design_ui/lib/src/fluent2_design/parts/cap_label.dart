/// Centres labels by their capital letters.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The height of Fluent2 Text's capital letters as a share of the font size.
const double fluent2CapHeight = 1434 / 2048;

/// Whether [fluent2CapCentred] does anything; for tests.
@visibleForTesting
bool debugFluent2CapCentring = true;

/// Centres [label], one line of text, by its capital letters instead of by the
/// line's height.
Widget fluent2CapCentred(Widget label) => debugFluent2CapCentring
    ? RawCapCenter(capHeightFactor: fluent2CapHeight, child: label)
    : label;

/// Keeps [control] centred on the first line of the text beside it, also with
/// large text.
Widget fluent2OnFirstLine(
  BuildContext context,
  TextStyle style,
  Widget control,
) {
  final size = style.fontSize ?? 14;
  final grown =
      (MediaQuery.textScalerOf(context).scale(size) - size) *
      (style.height ?? 1);
  if (grown <= 0) return control;
  return Padding(
    padding: EdgeInsets.only(top: grown / 2),
    child: control,
  );
}
