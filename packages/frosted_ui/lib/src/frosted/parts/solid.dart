import 'package:flutter/widgets.dart';

import '../components/glass.dart';
import '../theme.dart';

/// The background [wash] of a table or a toolbar. Under Reduce Transparency it
/// is laid on an opaque colour, so that nothing shows through behind the text,
/// but not on other glass, which is opaque itself then.
Color frostedWash(BuildContext context, Color wash) =>
    wash.a == 1 || !frostedOpaqueAt(context) || FrostedOnGlass.of(context)
    ? wash
    : Color.alphaBlend(wash, context.frostedTheme.materials.pane.opaque);
