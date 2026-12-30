import 'package:flutter/widgets.dart';

/// The height of a field with its label at the reader's text size: the least a
/// dialog or a popover leaves for its content.
double minimalFieldRoom(BuildContext context) =>
    26 + 36 * MediaQuery.textScalerOf(context).scale(16) / 16;
