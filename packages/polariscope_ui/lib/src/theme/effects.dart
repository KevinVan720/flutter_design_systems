import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetStatePropertyAll;
import 'package:ui_core/ui_core.dart';

import 'bands.dart';
import 'style.dart';

/// How strongly the colours in the plastic show, both on a press and without
/// one.
///
/// The presets go from [vivid] over [standard] and [quiet] to [plain], which
/// has only greys. Text is easy to read in all of them.
///
/// ```dart
/// PolariscopeThemeData.dark(effects: PolariscopeEffects.quiet)
/// ```
///
/// One component, or all of a kind, gets its own with [asStyle]:
///
/// ```dart
/// PolariscopeButton(style: PolariscopeEffects.vivid.asStyle(), onPressed: start, child: const Text('Start'))
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeEffects with Diagnosticable {
  /// Effects with every value given; the defaults are those of [standard].
  const PolariscopeEffects({
    this.orders = 2.4,
    this.press = 1.0,
    this.silhouette = 1.0,
    this.bands = const PolariscopeBands(),
  }) : assert(orders >= 0),
       assert(press >= 0),
       assert(silhouette >= 0 && silhouette <= 1);

  /// Many colours, with bands that move slowly by themselves.
  static const PolariscopeEffects vivid = PolariscopeEffects(
    orders: 5.0,
    bands: PolariscopeBands(
      strength: 1,
      cover: 1,
      width: 0.9,
      colors: 1.3,
      shift: 1.4,
      drift: 1,
    ),
  );

  /// The default.
  static const PolariscopeEffects standard = PolariscopeEffects();

  /// Fewer colours, and fainter bands.
  static const PolariscopeEffects quiet = PolariscopeEffects(
    orders: 1.2,
    bands: PolariscopeBands.calm,
  );

  /// Only greys, and only on a press.
  static const PolariscopeEffects plain = PolariscopeEffects(
    orders: 0.42,
    silhouette: 1.0,
    bands: PolariscopeBands.none,
  );

  /// How often the colours repeat between the edge and the middle of a full
  /// press.
  ///
  /// Up to about 0.5 there are only greys, up to 2 yellow, red and blue, and
  /// after that paler pinks and greens.
  final double orders;

  /// How strongly a touch presses the plastic; 1 is Polariscope's own.
  final double press;

  /// How clearly the edge of a component shows, from 0 to 1.
  final double silhouette;

  /// The bands of colour while nobody touches it.
  final PolariscopeBands bands;

  /// The place of the effects in a style. [asStyle] fills it.
  static const RawStyleSlot<PolariscopeEffects> slot =
      RawStyleSlot<PolariscopeEffects>('polariscope.effects', lerp: lerp);

  /// These effects as a style, for one component or, in the theme, for all of
  /// its kind, in place of the theme's.
  PolariscopeStyle asStyle() => PolariscopeStyle(
    slots: {slot: WidgetStatePropertyAll<PolariscopeEffects>(this)},
  );

  /// A copy with the given values replaced.
  PolariscopeEffects copyWith({
    double? orders,
    double? press,
    double? silhouette,
    PolariscopeBands? bands,
  }) => PolariscopeEffects(
    orders: orders ?? this.orders,
    press: press ?? this.press,
    silhouette: silhouette ?? this.silhouette,
    bands: bands ?? this.bands,
  );

  /// The effects at [t] between [a] and [b].
  static PolariscopeEffects lerp(
    PolariscopeEffects a,
    PolariscopeEffects b,
    double t,
  ) => PolariscopeEffects(
    orders: a.orders + (b.orders - a.orders) * t,
    press: a.press + (b.press - a.press) * t,
    silhouette: a.silhouette + (b.silhouette - a.silhouette) * t,
    bands: PolariscopeBands.lerp(a.bands, b.bands, t),
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeEffects &&
      other.orders == orders &&
      other.press == press &&
      other.silhouette == silhouette &&
      other.bands == bands;

  @override
  int get hashCode => Object.hash(orders, press, silhouette, bands);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('orders', orders))
      ..add(DoubleProperty('press', press))
      ..add(DoubleProperty('silhouette', silhouette))
      ..add(DiagnosticsProperty<PolariscopeBands>('bands', bands));
  }
}
