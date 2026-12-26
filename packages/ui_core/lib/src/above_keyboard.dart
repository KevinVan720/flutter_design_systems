import 'package:flutter/widgets.dart';

/// Keeps [child] in the room above the on-screen keyboard: a dialog laid out
/// in it rises as the keyboard comes up, frame by frame with it, and comes
/// back down as it goes. Without a keyboard it adds nothing.
///
/// What is inside is told there is no keyboard left to make way for, so a
/// part of its own that makes way for one (a `Scaffold`, an app's padding)
/// does not do so twice.
///
/// It goes round the `SafeArea` and the `Center` a design system's dialog
/// stands in:
///
/// ```dart
/// RawAboveKeyboard(
///   child: SafeArea(child: Center(child: SizedBox())),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawAboveKeyboard extends StatelessWidget {
  /// Keeps [child] above the keyboard.
  const RawAboveKeyboard({super.key, required this.child});

  /// What makes way for the keyboard.
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: child,
    ),
  );
}
