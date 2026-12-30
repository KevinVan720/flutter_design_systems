/// The space that pages keep free for the bar of the app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the pages in [child] how much space to keep free at the bottom for the
/// bar of the app.
///
/// A design system's shell puts it round its pages. Do the same if you build a
/// shell yourself.
///
/// ```dart
/// RawShellInsets(bottomInset: 80, child: const Text('Today'))
/// ```
///
/// {@category Navigation & shell}
class RawShellInsets extends InheritedWidget {
  /// Tells the pages in [child] to keep [bottomInset] free.
  const RawShellInsets({
    required this.bottomInset,
    required super.child,
    super.key,
  });

  /// The height to keep free, from the bottom of the screen.
  final double bottomInset;

  /// The height to keep free for the page of [context]. It is 0 without a
  /// shell, and on a page or a sheet that opened over the first page.
  static double of(BuildContext context) =>
      ModalRoute.of(context)?.isFirst == false
      ? 0
      : context
                .dependOnInheritedWidgetOfExactType<RawShellInsets>()
                ?.bottomInset ??
            0.0;

  @override
  bool updateShouldNotify(RawShellInsets oldWidget) =>
      bottomInset != oldWidget.bottomInset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('bottomInset', bottomInset));
  }
}
