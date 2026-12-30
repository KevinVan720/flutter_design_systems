/// Fluent's high-contrast colours, used by [Fluent2ThemeData.highContrast]:
/// white on black, bright blue for hovered and selected, yellow links and green
/// for disabled.
library;

import 'dart:ui' show Color;

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../colors.dart';
import 'presets.g.dart';

/// The page colour.
const Color fluent2ContrastPage = Color(0xFF000000);

/// Text and lines.
const Color fluent2ContrastInk = Color(0xFFFFFFFF);

/// What is hovered, selected or focused.
const Color fluent2ContrastBright = Color(0xFF1AEBFF);

/// What is disabled.
const Color fluent2ContrastOff = Color(0xFF3FF23F);

/// The background of what is hovered or pressed.
const Color fluent2ContrastPointed = Color(0xFF00363C);

/// The background of what is selected.
const Color fluent2ContrastChosen = Color(0xFF00545E);

const Color _link = Color(0xFFFFFF00);

/// All colours of the theme.
final Fluent2Colors fluent2ContrastColors = Fluent2Colors.fromMap({
  for (final MapEntry(key: token, value: own) in fluent2Dark.toMap().entries)
    token: _tokens[token] ?? _colorOf(token) ?? own,
});

/// The named colours. Only the full ones (`BorderActive`) keep their hue, for
/// charts.
final Fluent2SharedColors fluent2ContrastShared = Fluent2SharedColors.fromMap({
  for (final MapEntry(key: name, value: own)
      in fluent2SharedDark.toMap().entries)
    name: name.contains('BorderActive')
        ? _onBlack(own)
        : name.endsWith('Background1') || name.endsWith('Background2')
        ? fluent2ContrastPage
        : fluent2ContrastInk,
});

/// [hue], made lighter until it is readable on black.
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

/// The colour of a token, from its name; null for a shadow.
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

/// The tokens whose colour doesn't follow from their name.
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
