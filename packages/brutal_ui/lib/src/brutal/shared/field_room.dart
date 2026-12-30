import 'package:flutter/widgets.dart';

/// The height of a field with its label at the user's text size: a dialog, a
/// sheet or a popover leaves at least this much for its content before all of
/// it scrolls.
double brutalFieldRoom(BuildContext context) =>
    32 + 44 * MediaQuery.textScalerOf(context).scale(16) / 16;
