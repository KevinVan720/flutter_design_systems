import 'package:flutter/widgets.dart';

/// The height of a field with its label at the device's text size.
double ledgerFieldRoom(BuildContext context) =>
    33 + 35 * MediaQuery.textScalerOf(context).scale(16) / 16;
