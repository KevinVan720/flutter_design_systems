/// The name of a key without words, over it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child], a key called [name], under a [StudioTooltip] that says so,
/// unless an app put a tooltip of its own round the key.
Widget studioNamed(
  BuildContext context,
  String name, {
  required Widget child,
}) => name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : StudioTooltip(message: name, child: child);
