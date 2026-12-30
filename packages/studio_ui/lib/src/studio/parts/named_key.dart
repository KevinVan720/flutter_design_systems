/// [studioNamed], which gives a button with only an icon its tooltip.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child] with a [StudioTooltip] of [name], unless it already has a tooltip
/// round it.
Widget studioNamed(
  BuildContext context,
  String name, {
  required Widget child,
}) => name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : StudioTooltip(message: name, child: child);
