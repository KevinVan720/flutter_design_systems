/// The brackets around controls.
library;

import 'package:flutter/foundation.dart';

enum _Kind { square, round, angle, none, glyphs }

/// The brackets around a control, such as `[ ]`.
///
/// ```dart
/// const curly = TermBrackets.glyphs('{', '}');
/// ```
@immutable
class TermBrackets with Diagnosticable {
  const TermBrackets._(this._kind) : open = null, close = null;

  /// Characters of your own before and after the control.
  const TermBrackets.glyphs(String this.open, String this.close)
    : _kind = _Kind.glyphs;

  /// `[ ]`.
  static const square = TermBrackets._(_Kind.square);

  /// `( )`.
  static const round = TermBrackets._(_Kind.round);

  /// `< >`.
  static const angle = TermBrackets._(_Kind.angle);

  /// None. Their space stays empty.
  static const none = TermBrackets._(_Kind.none);

  final _Kind _kind;

  /// The character at the start; null for one of the pairs above.
  final String? open;

  /// The character at the end; null for one of the pairs above.
  final String? close;

  /// Whether it is `[ ]`.
  bool get isSquare => _kind == _Kind.square;

  /// Whether it is `( )`.
  bool get isRound => _kind == _Kind.round;

  /// Whether it is `< >`.
  bool get isAngle => _kind == _Kind.angle;

  /// Whether there are none.
  bool get isNone => _kind == _Kind.none;

  @override
  bool operator ==(Object other) =>
      other is TermBrackets &&
      other._kind == _kind &&
      other.open == open &&
      other.close == close;

  @override
  int get hashCode => Object.hash(_kind, open, close);

  @override
  String toStringShort() => switch (_kind) {
    _Kind.square => 'TermBrackets.square',
    _Kind.round => 'TermBrackets.round',
    _Kind.angle => 'TermBrackets.angle',
    _Kind.none => 'TermBrackets.none',
    _Kind.glyphs => 'TermBrackets.glyphs($open, $close)',
  };
}

/// The brackets for each kind of control, as [TermThemeData.brackets].
///
/// ```dart
/// final theme = TermThemeData.dark(
///   brackets: const TermBracketSet(button: TermBrackets.angle, chip: TermBrackets.none),
/// );
/// ```
@immutable
class TermBracketSet with Diagnosticable {
  /// Terminal's brackets, with the given ones replaced.
  const TermBracketSet({
    this.button = TermBrackets.square,
    this.checkbox = TermBrackets.square,
    this.radio = TermBrackets.round,
    this.chip = TermBrackets.round,
    this.toggle = TermBrackets.square,
    this.cell = TermBrackets.square,
  });

  /// Terminal's brackets: `( )` for radio buttons and chips, and `[ ]` for everything else.
  static const standard = TermBracketSet();

  /// Those of buttons, also of icon buttons, split buttons and toggle groups.
  final TermBrackets button;

  /// Those of checkboxes.
  final TermBrackets checkbox;

  /// Those of radio buttons.
  final TermBrackets radio;

  /// Those of chips.
  final TermBrackets chip;

  /// Those of switches.
  final TermBrackets toggle;

  /// Those inside a control, such as around a day of a calendar or a digit of a code.
  final TermBrackets cell;

  /// A copy with the given values replaced.
  TermBracketSet copyWith({
    TermBrackets? button,
    TermBrackets? checkbox,
    TermBrackets? radio,
    TermBrackets? chip,
    TermBrackets? toggle,
    TermBrackets? cell,
  }) => TermBracketSet(
    button: button ?? this.button,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    chip: chip ?? this.chip,
    toggle: toggle ?? this.toggle,
    cell: cell ?? this.cell,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBracketSet &&
      other.button == button &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.chip == chip &&
      other.toggle == toggle &&
      other.cell == cell;

  @override
  int get hashCode => Object.hash(button, checkbox, radio, chip, toggle, cell);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, value) in [
      ('button', button),
      ('checkbox', checkbox),
      ('radio', radio),
      ('chip', chip),
      ('toggle', toggle),
      ('cell', cell),
    ]) {
      properties.add(DiagnosticsProperty<TermBrackets>(name, value));
    }
  }
}
