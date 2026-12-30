/// How Claymorphism's corners are drawn in a web build.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether the corners are plain round ones, which are drawn faster, and not
/// continuous ones. By default this is only so in a web build without
/// WebAssembly. A test can set it.
bool clayPlainCorners = kIsWeb && !kIsWasm;

/// A border with [corners]: continuous ones, or plain round ones with
/// [clayPlainCorners].
OutlinedBorder clayCornerBorder(BorderRadiusGeometry corners) =>
    clayPlainCorners
    ? RoundedRectangleBorder(borderRadius: corners)
    : RoundedSuperellipseBorder(borderRadius: corners);
