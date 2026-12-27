/// The name of a button without words, over it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child], a button called [name], under a [BrutalTooltip] that says so,
/// unless an app put a tooltip of its own round the button.
Widget brutalNamed(
  BuildContext context,
  String name, {
  required Widget child,
}) => name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : BrutalTooltip(message: name, child: child);
