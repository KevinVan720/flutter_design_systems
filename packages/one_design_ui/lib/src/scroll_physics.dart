import 'package:flutter/widgets.dart';

/// How a page scrolls: like a list on Android, and it stops at its ends, where
/// [OneStretch] lets it stretch.
///
/// {@category App}
class OneScrollPhysics extends ClampingScrollPhysics {
  /// The way One UI does it.
  const OneScrollPhysics({super.parent});

  @override
  OneScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      OneScrollPhysics(parent: buildParent(ancestor));
}
