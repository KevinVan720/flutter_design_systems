/// Centres the label of a button or a chip.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The height of the font's capitals, as a part of the font size.
const double expressiveCapHeightFactor = 0.711;

/// Centres a [label] of one line by its capitals, as in a button. Don't use it
/// for an icon.
Widget expressiveCapLabel(Widget label) =>
    RawCapCenter(capHeightFactor: expressiveCapHeightFactor, child: label);
