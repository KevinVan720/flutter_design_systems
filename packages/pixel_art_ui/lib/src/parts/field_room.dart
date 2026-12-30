import 'package:flutter/widgets.dart';

/// The height of a field with its label at the reader's text size: the least a
/// dialog, a sheet or a popover leaves for its content before everything
/// scrolls.
double pixelFieldRoom(BuildContext context) =>
    44 + 24 * MediaQuery.textScalerOf(context).scale(16) / 16;
