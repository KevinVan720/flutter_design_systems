import 'package:flutter/widgets.dart';

/// The height of a field with its label at the user's text size. A dialog, a
/// sheet or a popover leaves its content at least that much before all of it
/// scrolls.
double streamlineFieldRoom(BuildContext context) =>
    33 + 37 * MediaQuery.textScalerOf(context).scale(16) / 16;
