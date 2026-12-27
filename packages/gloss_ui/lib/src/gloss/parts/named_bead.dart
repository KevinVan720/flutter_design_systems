/// The name of a bead without words, over it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child], a bead called [name], under a [GlossTooltip] that says so,
/// unless an app put a tooltip of its own round the bead.
Widget glossNamed(BuildContext context, String name, {required Widget child}) =>
    name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : GlossTooltip(message: name, child: child);
