/// The room that pages keep free at the bottom for a bar over them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_shell.dart';

/// Tells the pages in [child] how much room to keep free at the bottom, for a
/// bar of your own that lies over them. A [MinimalAppShell] doesn't need it.
class MinimalShellInsets extends InheritedWidget {
  /// Keeps [allowance] free in the pages in [child].
  const MinimalShellInsets({
    required this.allowance,
    required super.child,
    super.key,
  });

  /// The height to keep free, with the safe area.
  final double allowance;

  /// The height to keep free in [context]; 0 without one, and on any page but
  /// the first.
  static double of(BuildContext context) =>
      ModalRoute.of(context)?.isFirst == false
      ? 0
      : context
                .dependOnInheritedWidgetOfExactType<MinimalShellInsets>()
                ?.allowance ??
            0.0;

  @override
  bool updateShouldNotify(MinimalShellInsets old) => allowance != old.allowance;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('allowance', allowance));
  }
}
