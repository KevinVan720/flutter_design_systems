import 'package:ui_core/ui_core.dart';

import 'bands.dart';
import 'effects.dart';

/// The style of a component: ui_core's [RawStyle]. Each value can depend on the
/// state, such as hovered or pressed.
///
/// `backgroundColor` is a colour printed on the plastic; without one it is
/// clear. With one, the text is black or white, whichever is easier to read,
/// unless `foregroundColor` is set.
///
/// [PolariscopeBands.asStyle] and [PolariscopeEffects.asStyle] change the
/// colours in the plastic.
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
/// A component's own `style` says what it uses.
///
/// {@category Theme}
typedef PolariscopeStyle = RawStyle;

/// The effects and the bands in the styles of a component.
///
/// {@category Theme}
extension PolariscopeStyleOf on RawStyleOf {
  /// The effects of the first style that has any; null when none has.
  PolariscopeEffects? get effects => slot(PolariscopeEffects.slot);

  /// The bands of the first style that has any, by themselves or in its
  /// effects; null when none has.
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
