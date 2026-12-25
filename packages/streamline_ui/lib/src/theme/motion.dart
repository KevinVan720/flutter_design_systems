import 'package:flutter/foundation.dart';

/// How fast Streamline's keys answer a touch. With Reduce Motion every state
/// comes at once.
///
/// ```dart
/// // Heavy keys, slow to spring back.
/// StreamlineThemeData.light().copyWith(
///   motion: const StreamlineMotion(release: Duration(milliseconds: 420)),
/// )
/// ```
///
/// {@category Theme}
@immutable
class StreamlineMotion with Diagnosticable {
  /// The defaults are Streamline's.
  const StreamlineMotion({
    this.press = const Duration(milliseconds: 70),
    this.release = const Duration(milliseconds: 240),
  });

  /// How long a key takes down into its bezel.
  final Duration press;

  /// How long it takes to spring back.
  final Duration release;

  /// A copy with the given times replaced.
  StreamlineMotion copyWith({Duration? press, Duration? release}) =>
      StreamlineMotion(
        press: press ?? this.press,
        release: release ?? this.release,
      );

  @override
  bool operator ==(Object other) =>
      other is StreamlineMotion &&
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
