import 'package:ui_core/ui_core.dart';

import 'effects.dart';

/// How one Streamline part looks: ui_core's [RawStyle], as a part's `style`
/// and the theme's styles for each kind of part (such as
/// [StreamlineThemeData.buttonStyle]) take it. A part reads its own style
/// first, then its kind's on the theme, then Streamline's own drawing, field
/// by field.
///
/// * `backgroundColor` is the catalin a key is cast in. Chrome is metal and
///   takes none.
/// * `foregroundColor` is the legend's colour and, without an `iconColor`,
///   the icon's. On a catalin of your own the legend is black or white,
///   whichever reads.
/// * `borderRadius` is one radius for all four corners, its top start one.
/// * `padding` and `minimumSize` are taken as they are;
///   [StreamlineThemeData.density] does not change them.
/// * The part's own light: [StreamlineFinishStyle.asStyle] for how its chrome
///   is polished, [StreamlineEffects.asStyle] for all of it.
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
/// Each part's `style` says what it reads.
///
/// {@category Theme}
typedef StreamlineStyle = RawStyle;

/// The light a part's style layers give it.
///
/// {@category Theme}
extension StreamlineStyleOf on RawStyleOf {
  /// The part's effects: the nearest layer's [StreamlineEffects], else
  /// [theme]'s, with the finish of the nearest layer that gives either.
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
