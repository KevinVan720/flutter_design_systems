import 'package:flutter/widgets.dart';

/// How tall a field with its label stands at the reader's text size: the least
/// a dialog, a sheet or a popover leaves what it holds before all of it
/// scrolls.
double carbonFieldRoom(BuildContext context) =>
    34 + 38 * MediaQuery.textScalerOf(context).scale(16) / 16;
