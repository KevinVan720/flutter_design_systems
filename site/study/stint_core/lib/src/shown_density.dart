import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

/// The density of a look's theme on the platform in force. Such a theme takes
/// its density, [own], from the reader's device: [compact] on a computer,
/// [standard] on a phone. The documentation also shows a phone on a computer,
/// and a computer on a phone.
///
/// It stands in for what the packages' themes should do themselves: take their
/// density from the platform in force.
///
/// A style that sets a density keeps it. [fixed] says that it does where that
/// can't be seen: it sets one of these two.
T shownDensity<T>(
  BuildContext context,
  T own, {
  required T compact,
  required T standard,
  bool fixed = false,
}) {
  T on(TargetPlatform platform) => switch (RawInput.forPlatform(platform)) {
    RawInput.touch => standard,
    RawInput.pointer => compact,
  };
  return fixed || own != on(defaultTargetPlatform)
      ? own
      : on(RawPlatformScope.of(context));
}
