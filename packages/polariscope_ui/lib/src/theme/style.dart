import 'package:ui_core/ui_core.dart';

import 'bands.dart';
import 'effects.dart';

/// How one Polariscope part looks: ui_core's [RawStyle], as a part's `style`
/// and the theme's styles for each kind of part (such as
/// [PolariscopeThemeData.buttonStyle]) take it. A part reads its own style
/// first, then its kind's on the theme, then Polariscope's own drawing, field
/// by field.
///
/// * `backgroundColor` is the ink a face is printed in. Clear plastic has
///   none: it takes its colour from what it lies on and from its bands.
/// * `foregroundColor` is the words' colour and, without an `iconColor`, the
///   icons'. On an ink of your own the words are black or white, whichever
///   reads.
/// * `borderRadius` is one radius for all four corners, its top start one.
/// * `padding` and `minimumSize` are taken as they are;
///   [PolariscopeThemeData.density] does not change them.
/// * The part's own light: [PolariscopeBands.asStyle] for the bands it holds
///   at rest, [PolariscopeEffects.asStyle] for all of it.
///
/// ```dart
/// PolariscopeButton(
///   style: PolariscopeBands.rich.asStyle().copyWith(
///     borderRadius: const WidgetStatePropertyAll(BorderRadius.all(Radius.circular(6))),
///   ),
///   onPressed: start,
///   child: const Text('Start'),
/// )
/// ```
///
/// Each part's `style` says what it reads.
///
/// {@category Theme}
typedef PolariscopeStyle = RawStyle;

/// The light a part's style layers give it.
///
/// {@category Theme}
extension PolariscopeStyleOf on RawStyleOf {
  /// The nearest layer's [PolariscopeEffects], or null when none gives any.
  PolariscopeEffects? get effects => slot(PolariscopeEffects.slot);

  /// The bands of the nearest layer that gives any: its [PolariscopeBands],
  /// else its [effects]' own. Null when no layer gives either.
  PolariscopeBands? get bands {
    for (final layer in layers) {
      if (layer == null) continue;
      final one = RawStyleOf([layer], states);
      final given =
          one.slot(PolariscopeBands.slot) ??
          one.slot(PolariscopeEffects.slot)?.bands;
      if (given != null) return given;
    }
    return null;
  }
}
