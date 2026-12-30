import 'package:flutter/widgets.dart';

/// The height of a field with its label, which grows with the device's text
/// size.
double termFieldRoom(BuildContext context) =>
    72 * MediaQuery.textScalerOf(context).scale(16) / 16;
