import 'package:flutter/widgets.dart';

/// Keeps [child] above the on-screen keyboard, and moves it as the keyboard
/// opens and closes.
///
/// Put it round the `SafeArea` and the `Center` of a dialog. What is inside no
/// longer sees the keyboard, so a `Scaffold` in it doesn't make space for it a
/// second time.
///
/// ```dart
/// RawAboveKeyboard(
///   child: SafeArea(child: Center(child: SizedBox())),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawAboveKeyboard extends StatelessWidget {
  /// Keeps [child] above the on-screen keyboard.
  const RawAboveKeyboard({super.key, required this.child});

  /// The content.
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
