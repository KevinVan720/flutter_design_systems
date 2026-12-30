/// The colours for information, success, a warning and danger.
library;

import 'package:flutter/widgets.dart';

import 'theme.dart' show comicLightTones, comicDarkTones;

/// What a tag, a badge or a banner means, which gives it its colour and its
/// icon.
enum ComicTone {
  /// Information.
  info,

  /// Success.
  success,

  /// A warning.
  warning,

  /// An error, or something that destroys data.
  danger,
}

/// The colours of the four [ComicTone]s.
@immutable
class ComicTones {
  /// Creates the colours.
  const ComicTones({
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// The colour for information.
  final Color info;

  /// The colour for success.
  final Color success;

  /// The colour for a warning.
  final Color warning;

  /// The colour for danger.
  final Color danger;

  /// The colours in light mode.
  static const light = comicLightTones;

  /// The colours in dark mode.
  static const dark = comicDarkTones;

  /// The colour of [tone].
  Color of(ComicTone tone) => switch (tone) {
    ComicTone.info => info,
    ComicTone.success => success,
    ComicTone.warning => warning,
    ComicTone.danger => danger,
  };

  /// A copy with the given colours replaced.
  ComicTones copyWith({
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
  }) => ComicTones(
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  /// Between [a] and [b] at [t].
  static ComicTones lerp(ComicTones a, ComicTones b, double t) => ComicTones(
    info: Color.lerp(a.info, b.info, t)!,
    success: Color.lerp(a.success, b.success, t)!,
    warning: Color.lerp(a.warning, b.warning, t)!,
    danger: Color.lerp(a.danger, b.danger, t)!,
  );
  @override
  bool operator ==(Object other) =>
      other is ComicTones &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger;
  @override
  int get hashCode => Object.hash(info, success, warning, danger);
}
