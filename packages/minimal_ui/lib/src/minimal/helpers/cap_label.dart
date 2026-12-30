/// Centres a label by its capitals.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How tall Geist's and Geist Mono's capitals are, in em.
const double minimalCapHeight = 0.710;

/// Centres a [label] of one line by its capitals, as in a button. Don't use it
/// for an icon.
Widget minimalCapLabel(Widget label) =>
    RawCapCenter(capHeightFactor: minimalCapHeight, child: label);
