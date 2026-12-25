import 'package:flutter/widgets.dart';

/// How tall a field with its label stands at the reader's text size: the least
/// a side sheet leaves what it holds before all of it
/// scrolls.
double ledgerFieldRoom(BuildContext context) =>
    33 + 35 * MediaQuery.textScalerOf(context).scale(16) / 16;
