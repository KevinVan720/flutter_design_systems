import 'package:flutter/widgets.dart';

/// How a page scrolls: a thrown page runs as Android's lists do and stops at
/// its ends, where [OneStretch] lets it give way.
///
/// {@category App}
class OneScrollPhysics extends ClampingScrollPhysics {
  /// The look's own way.
  const OneScrollPhysics({super.parent});

  @override
  OneScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      OneScrollPhysics(parent: buildParent(ancestor));
}
