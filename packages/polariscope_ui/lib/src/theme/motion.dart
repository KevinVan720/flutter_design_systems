import 'package:flutter/foundation.dart';

/// How fast Polariscope's plastic answers.
///
/// ```dart
/// PolariscopeThemeData.night().copyWith(
///   motion: const PolariscopeMotion(release: Duration(milliseconds: 600)),
/// )
/// ```
///
/// Under Reduce Motion every change is immediate, whatever is given here.
///
/// {@category Theme}
@immutable
class PolariscopeMotion with Diagnosticable {
  /// Motion of the given lengths; the defaults are Polariscope's own.
  const PolariscopeMotion({
    this.press = const Duration(milliseconds: 100),
    this.release = const Duration(milliseconds: 250),
  });

  /// How long the rings take to spread from a finger or a pointer.
  final Duration press;

  /// How long they take to draw back once it lifts.
  final Duration release;

  /// A copy with the given lengths replaced.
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
