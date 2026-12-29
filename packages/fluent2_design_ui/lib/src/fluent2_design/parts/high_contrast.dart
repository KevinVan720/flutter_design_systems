/// Fluent's colours for high contrast, after its own high-contrast theme
/// (`@fluentui/tokens`, MIT): white words and lines on black, one bright blue
/// for what is under the pointer or chosen, links in yellow, what is off in
/// green. Not exported; [Fluent2ThemeData.highContrast] draws in them.
library;

import 'dart:ui' show Color;

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../colors.dart';
import 'presets.g.dart';

/// The page.
const Color fluent2ContrastPage = Color(0xFF000000);

/// Words and lines.
const Color fluent2ContrastInk = Color(0xFFFFFFFF);

/// What is under the pointer, chosen or has the focus.
const Color fluent2ContrastBright = Color(0xFF1AEBFF);

/// What is off.
const Color fluent2ContrastOff = Color(0xFF3FF23F);

/// The ground under what the pointer is on, and under what is chosen: deep
/// enough for white words and bright ones.
const Color fluent2ContrastPointed = Color(0xFF00363C);

/// See [fluent2ContrastPointed].
const Color fluent2ContrastChosen = Color(0xFF00545E);

const Color _link = Color(0xFFFFFF00);

/// Every alias colour.
final Fluent2Colors fluent2ContrastColors = Fluent2Colors.fromMap({
  for (final MapEntry(key: token, value: own) in fluent2Dark.toMap().entries)
    token: _tokens[token] ?? _colorOf(token) ?? own,
});

/// The shared palette. Its full colours (`BorderActive`) keep their hues, for
/// the marks and the shares of a chart that nothing else tells apart; a face
/// or a badge is told by its words and its line.
final Fluent2SharedColors fluent2ContrastShared = Fluent2SharedColors.fromMap({
  for (final MapEntry(key: name, value: own)
      in fluent2SharedDark.toMap().entries)
    name: name.contains('BorderActive')
        ? _onBlack(own)
        : name.endsWith('Background1') || name.endsWith('Background2')
        ? fluent2ContrastPage
        : fluent2ContrastInk,
});

/// [hue], as much lighter as it needs to stand out on the page.
Color _onBlack(Color hue) {
  var color = hue;
  for (
    var white = .05;
    RawPalette.contrastRatio(color, fluent2ContrastPage) < 4.5;
    white += .05
  ) {
    color = Color.lerp(hue, fluent2ContrastInk, white)!;
  }
  return color;
}

/// The colour of a token by its name: what it colours, and whether that is
/// under the pointer, pressed or chosen. Null for a shadow.
Color? _colorOf(String token) {
  bool has(String part) => token.contains(part);
  final pointed = has('Hover') || has('Pressed');
  final chosen = has('Selected') || has('Active') || has('compound');
  if (has('Shadow') || has('Overlay')) return null;
  if (has('Link')) return _link;
  if (has('Background')) {
    if (has('compound')) return fluent2ContrastBright;
    return pointed
        ? fluent2ContrastPointed
        : chosen
        ? fluent2ContrastChosen
        : fluent2ContrastPage;
  }
  if (has('Disabled')) return fluent2ContrastOff;
  return pointed || chosen ? fluent2ContrastBright : fluent2ContrastInk;
}

/// The tokens that don't go by their names.
const Map<String, Color> _tokens = {
  // See-through, so a line behind a tab goes on under it.
  'transparentBackground': Color(0x00000000),
  // The main button is white with black words, and bright under the pointer.
  'brandBackground': fluent2ContrastInk,
  'brandBackgroundHover': fluent2ContrastBright,
  'brandBackgroundPressed': fluent2ContrastBright,
  'brandBackgroundSelected': fluent2ContrastBright,
  'neutralForegroundOnBrand': fluent2ContrastPage,
  'brandBackgroundInverted': fluent2ContrastInk,
  'brandForegroundOnLight': fluent2ContrastPage,
  'neutralForegroundInverted': fluent2ContrastPage,
  'neutralForeground1Static': fluent2ContrastPage,
  'neutralBackgroundDisabled2': fluent2ContrastOff,
  // A state's fill, with black words on it.
  'statusSuccessBackground3': fluent2ContrastInk,
  'statusWarningBackground3': fluent2ContrastInk,
  'statusDangerBackground3': fluent2ContrastInk,
  'neutralStrokeOnBrand': fluent2ContrastPage,
  'strokeFocus1': fluent2ContrastPage,
  'strokeFocus2': fluent2ContrastBright,
};
