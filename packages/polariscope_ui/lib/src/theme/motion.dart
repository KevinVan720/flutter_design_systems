import 'package:flutter/foundation.dart';

/// How fast the plastic answers a press.
///
/// With Reduce Motion on, changes happen at once, whatever is set here.
///
/// ```dart
/// PolariscopeThemeData.dark().copyWith(
///   motion: const PolariscopeMotion(release: Duration(milliseconds: 600)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeMotion with Diagnosticable {
  /// Motion with the given durations; the defaults are Polariscope's own.
  const PolariscopeMotion({
    this.press = const Duration(milliseconds: 100),
    this.release = const Duration(milliseconds: 250),
  });

  /// How long the rings of colour take to grow under a press.
  final Duration press;

  /// How long they take to disappear after it.
  final Duration release;

  /// A copy with the given values replaced.
  PolariscopeMotion copyWith({Duration? press, Duration? release}) =>
      PolariscopeMotion(
        press: press ?? this.press,
        release: release ?? this.release,
      );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeMotion &&
      other.press == press &&
      other.release == release;

  @override
  int get hashCode => Object.hash(press, release);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('press', press))
      ..add(DiagnosticsProperty<Duration>('release', release));
  }
}
