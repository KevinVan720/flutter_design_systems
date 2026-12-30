import 'package:flutter/widgets.dart';

/// The height of a field with its label at the user's text size: the least that
/// a dialog, a sheet or a popover keeps for its content before all of it
/// scrolls.
double applianceFieldRoom(BuildContext context) =>
    34 + 42 * MediaQuery.textScalerOf(context).scale(16) / 16;
