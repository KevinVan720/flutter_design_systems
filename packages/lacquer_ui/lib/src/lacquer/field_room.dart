import 'package:flutter/widgets.dart';

/// The least height that a dialog, a sheet or a popover leaves for its content
/// before all of it scrolls: that of a field with its label.
double lacquerFieldRoom(BuildContext context) =>
    34 + 37 * MediaQuery.textScalerOf(context).scale(16) / 16;
