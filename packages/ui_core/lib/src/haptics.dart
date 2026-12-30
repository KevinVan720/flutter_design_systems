/// The vibrations that controls play.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'platform.dart';

/// The vibrations that ui_core's controls play, one callback for each moment. A
/// null callback plays nothing.
///
/// By default they are the platform's own; there are none on a desktop or the
/// web. Change them for a part of the app with a [RawHapticsScope], or use
/// [RawHaptics.silent] for none.
///
/// ```dart
/// RawHaptics.of(context).selectionChanged?.call();
/// ```
///
/// {@category Motion & haptics}
@immutable
class RawHaptics {
  /// The given callbacks; those you leave out play the platform's own.
  const RawHaptics({
    this.selectionChanged = HapticFeedback.selectionClick,
    this.longPress = _longPress,
    this.thresholdCrossed = HapticFeedback.lightImpact,
  });

  /// Plays nothing.
  const RawHaptics.silent()
    : selectionChanged = null,
      longPress = null,
      thresholdCrossed = null;

  /// A step from one value to the next: in a wheel picker, on a slider with
  /// divisions, or while dragging a rating. Null plays nothing.
  final VoidCallback? selectionChanged;

  /// A long press that opened a menu or picked up a row. Null plays nothing.
  final VoidCallback? longPress;

  /// A drag that has gone far enough to act when it is let go, such as a swipe
  /// action or closing a sheet. Null plays nothing.
  final VoidCallback? thresholdCrossed;

  /// The vibrations at [context]: the nearest [RawHapticsScope]'s, or the
  /// platform's own. The default for a long press follows
  /// [RawPlatformScope.of].
  static RawHaptics of(BuildContext context) {
    final haptics =
        context
            .dependOnInheritedWidgetOfExactType<RawHapticsScope>()
            ?.haptics ??
        const RawHaptics();
    final platform = RawPlatformScope.maybeOf(context);
    if (platform == null || haptics.longPress != _longPress) return haptics;
    return RawHaptics(
      selectionChanged: haptics.selectionChanged,
      longPress: _longPressOn(platform),
      thresholdCrossed: haptics.thresholdCrossed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawHaptics &&
      other.selectionChanged == selectionChanged &&
      other.longPress == longPress &&
      other.thresholdCrossed == thresholdCrossed;

  @override
  int get hashCode =>
      Object.hash(selectionChanged, longPress, thresholdCrossed);
}

// The platform's long-press feedback: Android's and Fuchsia's vibration (as
// Flutter's Feedback.forLongPress), iOS's medium impact (UIKit's context
// menus); nothing elsewhere.
void _longPress() => _longPressOn(defaultTargetPlatform)();

// [platform]'s long-press feedback, one function per platform's, so a table
// built for a scope compares equal to another for the same platform.
VoidCallback _longPressOn(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android || TargetPlatform.fuchsia => _vibrate,
  TargetPlatform.iOS => _mediumImpact,
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => _noLongPress,
};

void _vibrate() => HapticFeedback.vibrate();

void _mediumImpact() => HapticFeedback.mediumImpact();

void _noLongPress() {}

/// Sets the [haptics] of the controls below it.
///
/// ```dart
/// const RawHapticsScope(haptics: RawHaptics.silent(), child: Text('Quiet'))
/// ```
///
/// {@category Motion & haptics}
class RawHapticsScope extends InheritedWidget {
  /// Sets [haptics] for [child].
  const RawHapticsScope({
    super.key,
    required this.haptics,
    required super.child,
  });

  /// The vibrations below this widget.
  final RawHaptics haptics;

  @override
  bool updateShouldNotify(RawHapticsScope oldWidget) =>
      haptics != oldWidget.haptics;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawHaptics>('haptics', haptics));
  }
}
