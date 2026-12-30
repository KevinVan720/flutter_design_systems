/// The base class of render objects that only add information for a screen
/// reader.
library;

import 'package:flutter/rendering.dart';

import '../backdrop_blur.dart';

/// A render object that only adds information for a screen reader. It has the
/// size of its child and paints nothing itself.
///
/// Extend it so that ui_core's layout checks look through your render object
/// too. Describe it in [describeSemanticsConfiguration], and call `super`
/// first.
abstract class RenderSemanticsProxy extends RenderSemanticsAnnotations
    implements RawPaintsNothing {
  /// Creates it round [child].
  RenderSemanticsProxy([RenderBox? child])
    : super(
        child: child,
        properties: const SemanticsProperties(),
        container: false,
      );
}
