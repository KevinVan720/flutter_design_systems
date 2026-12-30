/// The characters of a spinner and of progress bars.
library;

import 'package:flutter/foundation.dart';

/// The characters that a [TermSpinner] shows one after the other; it is [TermThemeData.spinner].
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(spinner: TermSpinnerFrames.line);
/// const bounce = TermSpinnerFrames(['.', 'o', 'O', 'o'], interval: Duration(milliseconds: 120));
/// ```
@immutable
class TermSpinnerFrames with Diagnosticable {
  /// Shows each of [frames] for [interval].
  const TermSpinnerFrames(
    this.frames, {
    this.interval = const Duration(milliseconds: 80),
  });

  /// A dot that runs around, which Terminal uses without another set.
  static const braille = TermSpinnerFrames([
    '⠋',
    '⠙',
    '⠹',
    '⠸',
    '⠼',
    '⠴',
    '⠦',
    '⠧',
    '⠇',
    '⠏',
  ]);

  /// A gap that runs around.
  static const dots = TermSpinnerFrames([
    '⣾',
    '⣽',
    '⣻',
    '⢿',
    '⡿',
    '⣟',
    '⣯',
    '⣷',
  ]);

  /// A turning line, `| / - \\`.
  static const line = TermSpinnerFrames([
    '|',
    '/',
    '-',
    r'\',
  ], interval: Duration(milliseconds: 130));

  /// A dot that grows and shrinks.
  static const pulse = TermSpinnerFrames([
    '·',
    '•',
    '●',
    '•',
  ], interval: Duration(milliseconds: 160));

  /// The characters; at least one.
  final List<String> frames;

  /// How long each one is shown.
  final Duration interval;

  /// A copy with the given values replaced.
  TermSpinnerFrames copyWith({List<String>? frames, Duration? interval}) =>
      TermSpinnerFrames(
        frames ?? this.frames,
        interval: interval ?? this.interval,
      );

  @override
  bool operator ==(Object other) =>
      other is TermSpinnerFrames &&
      other.interval == interval &&
      listEquals(other.frames, frames);

  @override
  int get hashCode => Object.hash(interval, Object.hashAll(frames));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('frames', frames))
      ..add(DiagnosticsProperty<Duration>('interval', interval));
  }
}

/// The characters of a progress bar and a meter, or drawn blocks; it is [TermThemeData.bars].
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(bars: TermBarGlyphs.shades);
/// const arrows = TermBarGlyphs(full: '=', empty: ' ', partials: ['>']);
/// ```
@immutable
class TermBarGlyphs with Diagnosticable {
  /// Characters of your own.
  const TermBarGlyphs({
    required String this.full,
    required String this.empty,
    this.partials = const [],
  });

  const TermBarGlyphs._blocks()
    : full = null,
      empty = null,
      partials = const [];

  /// Drawn blocks, which Terminal uses without another set.
  static const blocks = TermBarGlyphs._blocks();

  /// `████░░░░`.
  static const shades = TermBarGlyphs(full: '█', empty: '░');

  /// `####....`.
  static const ascii = TermBarGlyphs(full: '#', empty: '.');

  /// `⣿⣿⣿⣦⣀⣀⣀`.
  static const braille = TermBarGlyphs(
    full: '⣿',
    empty: '⣀',
    partials: ['⣄', '⣤', '⣦', '⣶', '⣷'],
  );

  /// `●●●●○○○○`.
  static const dots = TermBarGlyphs(full: '●', empty: '○');

  /// The character for what is done; null for drawn blocks.
  final String? full;

  /// The character for what is left; null for drawn blocks.
  final String? empty;

  /// The characters for a cell that is partly done, from the least to the most.
  final List<String> partials;

  /// Whether it is [blocks].
  bool get isPainted => full == null;

  /// A copy with the given values replaced.
  TermBarGlyphs copyWith({
    String? full,
    String? empty,
    List<String>? partials,
  }) => TermBarGlyphs(
    full: full ?? this.full ?? '█',
    empty: empty ?? this.empty ?? '·',
    partials: partials ?? this.partials,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBarGlyphs &&
      other.full == full &&
      other.empty == empty &&
      listEquals(other.partials, partials);

  @override
  int get hashCode => Object.hash(full, empty, Object.hashAll(partials));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('full', full, defaultValue: null))
      ..add(StringProperty('empty', empty, defaultValue: null))
      ..add(IterableProperty<String>('partials', partials));
  }
}
