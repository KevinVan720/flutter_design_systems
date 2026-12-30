import 'package:flutter/widgets.dart';

/// The height of a field with its label at the current text size. A dialog, a
/// sheet or a popover leaves its content at least this much before all of it
/// scrolls.
double carbonFieldRoom(BuildContext context) =>
    34 + 38 * MediaQuery.textScalerOf(context).scale(16) / 16;
