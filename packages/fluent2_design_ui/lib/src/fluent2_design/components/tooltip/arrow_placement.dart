/// The place of a tooltip's or a popover's arrow.
library;

/// Where the arrow of a tooltip or a popover is.
///
/// ```dart
/// Fluent2ArrowPlacement()..offset = 24
/// ```
class Fluent2ArrowPlacement {
  /// Whether the bubble is above its control, with the arrow at the bottom.
  bool isAbove = true;

  /// How far the middle of the arrow is from the left edge.
  double offset = 0;
}
