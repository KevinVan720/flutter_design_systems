import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'haptics.dart' show RawHaptics;
import 'page_transitions.dart' show RawPageRoute;
import 'shortcut_label.dart' show rawShortcutLabel;
import 'tap_target.dart' show RawDensity, RawTapTargets;
import 'text_field.dart' show RawTextField;

/// Makes ui_core's widgets below it behave as on [platform], as
/// `ThemeData.platform` does for Material's. Use it to preview one platform on
/// another, or in a test.
///
/// These follow it: a [RawTextField]'s caret, taps, handles and menu, the swipe
/// back of a [RawPageRoute], [RawTapTargets.of] and [RawHaptics.of].
///
/// These don't: a text field's editing keys, spell check, [rawShortcutLabel],
/// [RawDensity.adaptivePlatformDensity] and scrolling. Set the density in the
/// theme, and scrolling with a [ScrollConfiguration]:
///
/// ```dart
/// RawPlatformScope(
///   platform: TargetPlatform.iOS,
///   child: ScrollConfiguration(
///     behavior: ScrollConfiguration.of(context)
///         .copyWith(platform: TargetPlatform.iOS),
///     child: const Text('Preview'),
///   ),
/// )
/// ```
///
/// {@category Styles & themes}
class RawPlatformScope extends InheritedTheme {
  /// Sets [platform] for [child].
  const RawPlatformScope({
    super.key,
    required this.platform,
    required super.child,
  });

  /// The platform the widgets below behave as.
  final TargetPlatform platform;

  /// The nearest scope's platform; null without one. [context] is rebuilt when
  /// it changes.
  static TargetPlatform? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawPlatformScope>()?.platform;

  /// The nearest scope's platform, or the device's ([defaultTargetPlatform]).
  /// [context] is rebuilt when it changes.
  static TargetPlatform of(BuildContext context) =>
      maybeOf(context) ?? defaultTargetPlatform;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawPlatformScope(platform: platform, child: child);

  @override
  bool updateShouldNotify(RawPlatformScope oldWidget) =>
      platform != oldWidget.platform;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', platform));
  }
}
