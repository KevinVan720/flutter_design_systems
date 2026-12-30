import 'package:ui_core/ui_core.dart';

import 'effects.dart';

/// The style of one component, or of all of its kind in the theme (as [StreamlineThemeData.buttonStyle]). It is
/// ui_core's [RawStyle]. Each component's `style` says which properties it uses; its own come before the theme's.
///
/// `backgroundColor` colours plastic, not chrome. A label on it is black or white unless you give a `foregroundColor`.
/// The corners all take the radius of the top start one. [StreamlineFinishStyle.asStyle] sets how the chrome is
/// polished, [StreamlineEffects.asStyle] all of the shine.
///
/// ```dart
/// StreamlineButton(
///   style: StreamlineFinish.satin.asStyle().copyWith(
///     borderRadius: const WidgetStatePropertyAll(BorderRadius.all(Radius.circular(8))),
///   ),
///   onPressed: start,
///   child: const Text('Start'),
/// )
/// ```
///
/// {@category Theme}
typedef StreamlineStyle = RawStyle;

/// The effects in a component's style layers.
///
/// {@category Theme}
extension StreamlineStyleOf on RawStyleOf {
  /// The effects of the nearest layer that has any, else [theme]'s, with the
  /// finish of the nearest layer that gives one.
  StreamlineEffects effects(StreamlineEffects theme) {
    var given = theme;
    for (final layer in layers.reversed) {
      if (layer == null) continue;
      final one = RawStyleOf([layer], states);
      given = one.slot(StreamlineEffects.slot) ?? given;
      final finish = one.slot(StreamlineFinishStyle.slot);
      if (finish != null) given = given.copyWith(finish: finish);
    }
    return given;
  }
}
