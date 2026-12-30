import 'package:flutter/widgets.dart';

/// The height of a field with its label, in the user's text size. A dialog or a
/// sheet keeps this much for its content before all of it scrolls.
double keycapFieldRoom(BuildContext context) =>
    32 + 44 * MediaQuery.textScalerOf(context).scale(16) / 16;
