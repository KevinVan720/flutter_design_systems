import 'package:flutter/widgets.dart';

/// The height of a field with its label at the user's text size: the least that
/// a dialog or a sheet leaves for its content.
double expressiveFieldRoom(BuildContext context) =>
    16 + 40 * MediaQuery.textScalerOf(context).scale(16) / 16;
