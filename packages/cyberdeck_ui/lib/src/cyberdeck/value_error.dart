import 'package:flutter/widgets.dart';

/// Tells a button that the control it belongs to has an error, for a screen
/// reader, as in a file upload.
class CyberdeckValueError extends InheritedWidget {
  /// Tells [child] whether there is an [error].
  const CyberdeckValueError({
    super.key,
    required this.error,
    required super.child,
  });

  /// Whether there is an error.
  final bool error;

  /// Whether the control around [context] has an error.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CyberdeckValueError>()
          ?.error ??
      false;

  @override
  bool updateShouldNotify(CyberdeckValueError old) => old.error != error;
}
