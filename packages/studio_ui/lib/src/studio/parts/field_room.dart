import 'package:flutter/widgets.dart';

/// The height of a field with its label at the user's text size. A dialog, a
/// sheet or a popover leaves at least this much for its content.
double studioFieldRoom(BuildContext context) =>
    28 + 44 * MediaQuery.textScalerOf(context).scale(16) / 16;
