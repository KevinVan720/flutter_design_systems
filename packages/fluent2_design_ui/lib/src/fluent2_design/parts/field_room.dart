import 'package:flutter/widgets.dart';

/// The height of a field with its label at the current text size.
double fluent2FieldRoom(BuildContext context) =>
    16 + 40 * MediaQuery.textScalerOf(context).scale(16) / 16;
