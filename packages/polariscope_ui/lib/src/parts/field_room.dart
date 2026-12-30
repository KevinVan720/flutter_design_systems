import 'package:flutter/widgets.dart';

/// The height of a field with its label, at the user's text size. A dialog, a
/// sheet or a popover leaves at least this for its content.
double polariscopeFieldRoom(BuildContext context) =>
    30 + 40 * MediaQuery.textScalerOf(context).scale(16) / 16;
