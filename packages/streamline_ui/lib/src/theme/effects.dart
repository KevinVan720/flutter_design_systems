import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetStatePropertyAll;
import 'package:ui_core/ui_core.dart';

import 'style.dart';

/// How the chrome is polished.
///
/// {@category Theme}
enum StreamlineFinish {
  /// A mirror with soft changes from light to dark. The default.
  mirror,

  /// A satin polish: light at the top, grey at the bottom, with a faint
  /// reflection.
  satin,

  /// Brushed metal, almost flat.
  brushed,
}

/// A finish for one component, or for every component of a kind.
///
/// {@category Theme}
extension StreamlineFinishStyle on StreamlineFinish {
  /// The place of a finish in a style. [asStyle] fills it.
  static const RawStyleSlot<StreamlineFinish> slot =
      RawStyleSlot<StreamlineFinish>('streamline.finish', lerp: _lerp);

  static StreamlineFinish _lerp(
    StreamlineFinish a,
    StreamlineFinish b,
    double t,
  ) => t < 0.5 ? a : b;

  /// This finish as a `style`, for one component or, in the theme, for all of
  /// its kind. The other effects stay the theme's.
  ///
  /// ```dart
  /// StreamlineButton.chrome(style: StreamlineFinish.brushed.asStyle(), onPressed: open, child: const Text('Open'))
  /// ```
  StreamlineStyle asStyle() => StreamlineStyle(
    slots: {slot: WidgetStatePropertyAll<StreamlineFinish>(this)},
  );
}

/// How strongly the chrome, plastic and enamel shine and follow a mouse.
///
/// Four presets go from [vivid] to [plain], and each value can be set by
/// itself. Text can be read in all of them.
///
/// {@category Theme}
@immutable
class StreamlineEffects with Diagnosticable {
  /// Effects with every value given; the defaults are those of [standard].
  const StreamlineEffects({
    this.finish = StreamlineFinish.mirror,
    this.reflection = 0.5,
    this.glossReflection = 1 / 6,
    this.ornament = true,
    this.lampGlow = 1,
  }) : assert(reflection >= 0 && reflection <= 1),
       assert(glossReflection >= 0 && glossReflection <= 1),
       assert(lampGlow >= 0 && lampGlow <= 1);

  /// A brighter reflection under the mouse.
  static const StreamlineEffects vivid = StreamlineEffects(
    reflection: 0.75,
    glossReflection: 0.25,
  );

  /// The default.
  static const StreamlineEffects standard = StreamlineEffects();

  /// Satin chrome, with a fainter reflection and a softer lamp.
  static const StreamlineEffects quiet = StreamlineEffects(
    finish: StreamlineFinish.satin,
    reflection: 1 / 3,
    glossReflection: 1 / 9,
    lampGlow: 0.6,
  );

  /// Brushed chrome, without a reflection under the mouse and without ornament.
  /// The focus light still shows.
  static const StreamlineEffects plain = StreamlineEffects(
    finish: StreamlineFinish.brushed,
    reflection: 0,
    glossReflection: 0,
    ornament: false,
    lampGlow: 0.3,
  );

  /// How the chrome is polished.
  final StreamlineFinish finish;

  /// How strongly chrome reflects the lamp under a mouse, 0 to 1; 0 shows no
  /// reflection.
  ///
  /// The reflection is an upright streak that follows the pointer and goes when
  /// it leaves. In dark mode it is half as strong.
  final double reflection;

  /// How strongly glossy plastic, enamel and glass reflect the lamp under a
  /// mouse, 0 to 1; 0 shows no reflection.
  final double glossReflection;

  /// Whether large surfaces, as pages, cards and bars, have ornament: lines,
  /// dots and sparkles.
  final bool ornament;

  /// How far the light of the focus and of a lit label reaches past its edge, 0
  /// to 1. The focus shows at 0 too.
  final double lampGlow;

  /// The place of the effects in a style. [asStyle] fills it.
  static const RawStyleSlot<StreamlineEffects> slot =
      RawStyleSlot<StreamlineEffects>('streamline.effects', lerp: lerp);

  /// These effects as a `style`, for one component or, in the theme, for all of
  /// its kind, in place of the theme's.
  ///
  /// ```dart
  /// StreamlineThemeData.light().copyWith(buttonStyle: StreamlineEffects.plain.asStyle())
  /// ```
  StreamlineStyle asStyle() => StreamlineStyle(
    slots: {slot: WidgetStatePropertyAll<StreamlineEffects>(this)},
  );

  /// The effects at [t] between [a] and [b].
  static StreamlineEffects lerp(
    StreamlineEffects a,
    StreamlineEffects b,
    double t,
  ) => StreamlineEffects(
    finish: t < 0.5 ? a.finish : b.finish,
    reflection: a.reflection + (b.reflection - a.reflection) * t,
    glossReflection:
        a.glossReflection + (b.glossReflection - a.glossReflection) * t,
    ornament: t < 0.5 ? a.ornament : b.ornament,
    lampGlow: a.lampGlow + (b.lampGlow - a.lampGlow) * t,
  );

  /// A copy with the given values replaced.
  StreamlineEffects copyWith({
    StreamlineFinish? finish,
    double? reflection,
    double? glossReflection,
    bool? ornament,
    double? lampGlow,
  }) => StreamlineEffects(
    finish: finish ?? this.finish,
    reflection: reflection ?? this.reflection,
    glossReflection: glossReflection ?? this.glossReflection,
    ornament: ornament ?? this.ornament,
    lampGlow: lampGlow ?? this.lampGlow,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineEffects &&
      other.finish == finish &&
      other.reflection == reflection &&
      other.glossReflection == glossReflection &&
      other.ornament == ornament &&
      other.lampGlow == lampGlow;

  @override
  int get hashCode =>
      Object.hash(finish, reflection, glossReflection, ornament, lampGlow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StreamlineFinish>('finish', finish))
      ..add(DoubleProperty('reflection', reflection))
      ..add(DoubleProperty('glossReflection', glossReflection))
      ..add(FlagProperty('ornament', value: ornament, ifFalse: 'no ornament'))
      ..add(DoubleProperty('lampGlow', lampGlow));
  }
}
