import 'package:flutter/widgets.dart';

/// Marks [child] as a button's surface for the tests that check whether a label
/// is in its middle.
class RetroDesktopFaceBounds extends StatelessWidget {
  /// Around [child].
  const RetroDesktopFaceBounds({super.key, required this.child});

  /// The surface.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
