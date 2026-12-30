import 'package:flutter/widgets.dart';

/// The height of a text field with its label at the reader's text size. A
/// dialog, a sheet or a popover leaves at least that much for its content,
/// before all of it scrolls.
double frostedFieldRoom(BuildContext context) =>
    33 + 35 * MediaQuery.textScalerOf(context).scale(16) / 16;
