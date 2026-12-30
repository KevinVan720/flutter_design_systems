/// The name of a button that shows only an icon.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child], a button, with a [BrutalTooltip] that says its [name], unless it
/// has a tooltip already.
Widget brutalNamed(
  BuildContext context,
  String name, {
  required Widget child,
}) => name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : BrutalTooltip(message: name, child: child);
