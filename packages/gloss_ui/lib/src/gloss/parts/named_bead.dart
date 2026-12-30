/// Names a button without a label.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../popovers.dart';

/// [child], a button called [name], in a [GlossTooltip] unless the app gave it
/// one.
Widget glossNamed(BuildContext context, String name, {required Widget child}) =>
    name.isEmpty || RawTooltipSemantics.isRound(context)
    ? child
    : GlossTooltip(message: name, child: child);
