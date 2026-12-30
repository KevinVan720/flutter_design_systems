// A part's tracking: none right to left, where Arabic's letters join.
import 'package:flutter/widgets.dart';

/// [spacing] between letters; 0 in an app that runs from right to left, because
/// Arabic letters are joined.
double lacquerTracking(BuildContext context, double spacing) =>
    Directionality.maybeOf(context) == TextDirection.rtl ? 0 : spacing;
