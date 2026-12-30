// How Fluent 2's parts keep a state's signal under an app's style.
import 'package:flutter/widgets.dart';

import '../component_themes.dart' show Fluent2Style;
import '../styled.dart';

/// Whether a component keeps its own colour for an error or for disabled
/// although a style sets one. It does when the style gives the same value for
/// all states; a value for that state alone wins.
bool fluent2KeepsSignal(
  List<Fluent2Style?> layers,
  Set<WidgetState> states,
  Object? Function(Fluent2StyleOf look) slot,
) {
  if (!states.contains(WidgetState.error) &&
      !states.contains(WidgetState.disabled)) {
    return false;
  }
  final calm = {...states}
    ..remove(WidgetState.error)
    ..remove(WidgetState.disabled);
  return slot(Fluent2StyleOf(layers, states)) ==
      slot(Fluent2StyleOf(layers, calm));
}

/// Whether a component keeps its own border colour for an error or for
/// disabled; see [fluent2KeepsSignal].
bool fluent2KeepsBorder(Fluent2StyleOf look) => fluent2KeepsSignal(
  look.layers,
  look.states,
  (s) => (s.side?.color, s.sideColor),
);

/// A component's border: the style's `side`, or else its `sideColor`, or else
/// [own], at [width]. For an error or for disabled, the colour can stay [own];
/// see [fluent2KeepsBorder].
BorderSide fluent2StateBorder(Fluent2StyleOf look, Color own, double width) {
  final side = look.side;
  if (fluent2KeepsBorder(look)) {
    return side == null
        ? BorderSide(color: own, width: width)
        : side.copyWith(color: own);
  }
  return side ?? BorderSide(color: look.sideColor ?? own, width: width);
}
