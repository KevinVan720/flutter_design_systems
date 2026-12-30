import 'package:flutter/widgets.dart';

/// How much height a dialog, a sheet or a popover keeps for a field with its
/// label before all of it scrolls. It grows with the text size.
double cyberdeckFieldRoom(BuildContext context) =>
    30 + 38 * MediaQuery.textScalerOf(context).scale(16) / 16;
