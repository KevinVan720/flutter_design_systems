import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/hct.dart';

import 'motion.dart';
import 'shapes.dart';

/// Draws behind or in front of a component's content for its [states], as
/// Material's `ButtonStyle.backgroundBuilder` and `foregroundBuilder`. [child]
/// is what the component would draw there itself; it can be null for a
/// background.
///
/// {@category Styles & themes}
typedef RawStyleWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
);

/// The key of a style property that only one design system has, kept in
/// [RawStyle.slots] and read with [RawStyleOf.slot]. With it no design system
/// has to subclass [RawStyle].
///
/// Declare each key once, as a constant: a key equals only itself.
///
/// ```dart
/// const relief = RawStyleSlot<double>('demo.relief');
/// const raised = RawStyle(slots: {relief: WidgetStatePropertyAll(2.0)});
/// final depth = const RawStyleOf([raised], {}).slot(relief);
/// ```
///
/// {@category Styles & themes}
@immutable
final class RawStyleSlot<T> {
  /// A property called [name], blended by [lerp].
  const RawStyleSlot(this.name, {this.lerp});

  /// Its name when debugging: the design system's, a dot, then the property's.
  final String name;

  /// Blends two values; null switches from one to the other halfway.
  final T Function(T a, T b, double t)? lerp;

  // Between [a] and [b], each a value of this slot or null.
  Object? _lerp(Object? a, Object? b, double t) {
    final blend = lerp;
    if (blend == null || a is! T || b is! T) return t < .5 ? a : b;
    return blend(a, b, t);
  }

  // [value] as this slot's type.
  T? _cast(Object? value) => value as T?;

  @override
  String toString() => 'RawStyleSlot<$T>($name)';
}

/// How a component is drawn, as Material's `ButtonStyle`. Most properties can
/// differ by state.
///
/// A property that is null, or null for the current states, comes from the
/// component theme, then the theme, then the design system's default.
///
/// | property | what it sets |
/// |---|---|
/// | [backgroundColor] | the background |
/// | [foregroundColor] | the text and icons |
/// | [iconColor] | the icons, where they differ from the text |
/// | [sideColor] | the border's colour |
/// | [overlayColor] | the colour laid over it, by state |
/// | [side] | the whole border; wins over [sideColor] |
/// | [shape] | the outline; wins over [borderRadius] and [corners] |
/// | [borderRadius] | the radius of each corner; wins over [corners] |
/// | [corners] | the step of the corner scale for each corner |
/// | [padding] | the space between the border and the content |
/// | [minimumSize] | the smallest size |
/// | [maximumSize] | the largest size |
/// | [fixedSize] | the size, between the smallest and the largest |
/// | [alignment] | where the content stands |
/// | [textStyle] | the text style, without its colour |
/// | [iconSize] | the size of the icons |
/// | [mouseCursor] | the mouse cursor |
/// | [depth] | the design system's own depth or shadow: 1 as designed, 0 flat |
/// | [shadows] | your own shadows; win over [depth] |
/// | [tapTargetSize] | the smallest tap target |
/// | [motion] | how it moves between states |
/// | [backgroundBuilder] | drawn behind the content |
/// | [foregroundBuilder] | drawn in front of the content |
///
/// Not every component uses every property; its `style` says which. A design
/// system adds properties of its own with [slots].
///
/// See also [RawStyleOf], which reads a component's styles, and
/// [RawStateTones], the hover, press and disabled colours of [RawStyle.from].
///
/// ```dart
/// final style = RawStyle(
///   backgroundColor: WidgetStateProperty.resolveWith(
///     (states) => states.contains(WidgetState.pressed)
///         ? const Color(0xFF1D4ED8)
///         : const Color(0xFF2563EB),
///   ),
///   padding: const WidgetStatePropertyAll(
///     EdgeInsets.symmetric(horizontal: 20),
///   ),
/// );
/// ```
///
/// {@category Styles & themes}
@immutable
class RawStyle with Diagnosticable {
  /// A style with the given properties; the others are null.
  ///
  /// [fill], [foreground], [edge] and [overlay] are the old names of
  /// [backgroundColor], [foregroundColor], [sideColor] and [overlayColor]:
  /// give one of each pair.
  const RawStyle({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    this.iconColor,
    WidgetStateProperty<Color?>? sideColor,
    WidgetStateProperty<Color?>? overlayColor,
    this.side,
    this.shape,
    this.borderRadius,
    this.corners,
    this.padding,
    this.minimumSize,
    this.maximumSize,
    this.fixedSize,
    this.alignment,
    this.textStyle,
    this.iconSize,
    this.mouseCursor,
    this.depth,
    this.shadows,
    this.tapTargetSize,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.slots = const {},
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? edge,
    @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? overlay,
  }) : assert(
         backgroundColor == null || fill == null,
         'fill is the old name of backgroundColor: give one',
       ),
       assert(
         foregroundColor == null || foreground == null,
         'foreground is the old name of foregroundColor: give one',
       ),
       assert(
         sideColor == null || edge == null,
         'edge is the old name of sideColor: give one',
       ),
       assert(
         overlayColor == null || overlay == null,
         'overlay is the old name of overlayColor: give one',
       ),
       backgroundColor = backgroundColor ?? fill,
       foregroundColor = foregroundColor ?? foreground,
       sideColor = sideColor ?? edge,
       overlayColor = overlayColor ?? overlay;

  /// A style from plain values, as Material's `ButtonStyle.styleFrom`.
  ///
  /// [tones] derives the hovered, focused, pressed and disabled colours from
  /// the ones you give. [disabledBackgroundColor] and [disabledForegroundColor]
  /// replace the derived ones, the second for text and icons but not for the
  /// border. The overlay colour comes from [foregroundColor].
  ///
  /// ```dart
  /// RawStyle.from(
  ///   backgroundColor: const Color(0xFF2563EB),
  ///   foregroundColor: const Color(0xFFFFFFFF),
  ///   borderRadius: const BorderRadius.all(Radius.circular(10)),
  /// )
  /// ```
  factory RawStyle.from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? sideColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    RawStateTones tones = const RawStateTones.layer(),
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    Color? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    Color? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    Color? edge,
    @Deprecated(
      'Use disabledBackgroundColor. This was renamed in ui_core 3.1.0.',
    )
    Color? disabledFill,
    @Deprecated(
      'Use disabledForegroundColor. This was renamed in ui_core 3.1.0.',
    )
    Color? disabledForeground,
  }) => _from(
    backgroundColor: backgroundColor ?? fill,
    foregroundColor: foregroundColor ?? foreground,
    iconColor: iconColor,
    sideColor: sideColor ?? edge,
    disabledBackgroundColor: disabledBackgroundColor ?? disabledFill,
    disabledForegroundColor: disabledForegroundColor ?? disabledForeground,
    tones: tones,
    side: side,
    shape: shape,
    borderRadius: borderRadius,
    corners: corners,
    padding: padding,
    minimumSize: minimumSize,
    maximumSize: maximumSize,
    fixedSize: fixedSize,
    alignment: alignment,
    textStyle: textStyle,
    iconSize: iconSize,
    enabledMouseCursor: enabledMouseCursor,
    disabledMouseCursor: disabledMouseCursor,
    depth: depth,
    shadows: shadows,
    tapTargetSize: tapTargetSize,
    motion: motion,
  );

  static RawStyle _from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? sideColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    required RawStateTones tones,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
  }) {
    WidgetStateProperty<T?>? all<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll<T?>(value);
    bool off(Set<WidgetState> states) => states.contains(WidgetState.disabled);
    WidgetStateProperty<Color?>? ink(Color? base) =>
        base == null && disabledForegroundColor == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => off(states) && disabledForegroundColor != null
                ? disabledForegroundColor
                : (base == null ? null : tones.foreground(base, states)),
          );
    return RawStyle(
      backgroundColor:
          backgroundColor == null && disabledBackgroundColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => off(states) && disabledBackgroundColor != null
                  ? disabledBackgroundColor
                  : (backgroundColor == null
                        ? null
                        : tones.fill(backgroundColor, states)),
            ),
      foregroundColor: ink(foregroundColor),
      iconColor: iconColor == null ? null : ink(iconColor),
      sideColor: sideColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => tones.foreground(sideColor, states),
            ),
      overlayColor: foregroundColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => tones.overlay(foregroundColor, states),
            ),
      side: all(side),
      shape: all(shape),
      borderRadius: all(borderRadius),
      corners: all(corners),
      padding: all(padding),
      minimumSize: all(minimumSize),
      maximumSize: all(maximumSize),
      fixedSize: all(fixedSize),
      alignment: alignment,
      textStyle: all(textStyle),
      iconSize: all(iconSize),
      mouseCursor: enabledMouseCursor == null && disabledMouseCursor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) =>
                  off(states) ? disabledMouseCursor : enabledMouseCursor,
            ),
      depth: all(depth),
      shadows: all(shadows),
      tapTargetSize: tapTargetSize,
      motion: motion,
    );
  }

  /// Several styles as one: for each property and state, the first of [layers]
  /// that has a value. [merge] instead takes a property whole, for all states.
  ///
  /// ```dart
  /// final forwarded = RawStyle.layered([style, themed]);
  /// ```
  factory RawStyle.layered(List<RawStyle?> layers) {
    final source = List<RawStyle>.unmodifiable(layers.whereType<RawStyle>());
    WidgetStateProperty<T?>? combine<T>(
      WidgetStateProperty<T?>? Function(RawStyle) slot,
    ) {
      final values = source
          .map(slot)
          .whereType<WidgetStateProperty<T?>>()
          .toList(growable: false);
      if (values.isEmpty) return null;
      if (values.length == 1) return values.single;
      return WidgetStateProperty.resolveWith((states) {
        for (final property in values) {
          final value = property.resolve(states);
          if (value != null) return value;
        }
        return null;
      });
    }

    T? firstOf<T>(T? Function(RawStyle) slot) {
      for (final layer in source) {
        final value = slot(layer);
        if (value != null) return value;
      }
      return null;
    }

    return RawStyle(
      backgroundColor: combine((s) => s.backgroundColor),
      foregroundColor: combine((s) => s.foregroundColor),
      iconColor: combine((s) => s.iconColor),
      sideColor: combine((s) => s.sideColor),
      overlayColor: combine((s) => s.overlayColor),
      side: combine((s) => s.side),
      shape: combine((s) => s.shape),
      borderRadius: combine((s) => s.borderRadius),
      corners: combine((s) => s.corners),
      padding: combine((s) => s.padding),
      minimumSize: combine((s) => s.minimumSize),
      maximumSize: combine((s) => s.maximumSize),
      fixedSize: combine((s) => s.fixedSize),
      alignment: firstOf((s) => s.alignment),
      textStyle: combine((s) => s.textStyle),
      iconSize: combine((s) => s.iconSize),
      mouseCursor: combine((s) => s.mouseCursor),
      depth: combine((s) => s.depth),
      shadows: combine((s) => s.shadows),
      tapTargetSize: firstOf((s) => s.tapTargetSize),
      motion: firstOf((s) => s.motion),
      backgroundBuilder: firstOf((s) => s.backgroundBuilder),
      foregroundBuilder: firstOf((s) => s.foregroundBuilder),
      slots: {
        for (final key in {for (final s in source) ...s.slots.keys})
          key: combine((s) => s.slots[key])!,
      },
    );
  }

  /// The background colour.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// The colour of text, icons and marks on the background.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// The colour of icons; null uses [foregroundColor].
  final WidgetStateProperty<Color?>? iconColor;

  /// The border's colour, at the design system's width.
  final WidgetStateProperty<Color?>? sideColor;

  /// The colour laid over the component, by state. Each design system decides
  /// for which states it has one of its own.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The old name of [backgroundColor].
  @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get fill => backgroundColor;

  /// The old name of [foregroundColor].
  @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get foreground => foregroundColor;

  /// The old name of [sideColor].
  @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get edge => sideColor;

  /// The old name of [overlayColor].
  @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get overlay => overlayColor;

  /// The whole border, colour and width. It wins over [sideColor].
  final WidgetStateProperty<BorderSide?>? side;

  /// The outline, as Material's `ButtonStyle.shape`: any [OutlinedBorder]. It
  /// wins over [borderRadius] and [corners].
  ///
  /// Inner outlines, such as a focus ring, stay parallel to it only for a
  /// [RawCornerBorder] and Flutter's own rounded, bevelled, superellipse and
  /// stadium borders.
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// The radius of each corner, in the design system's corner style. It wins
  /// over [corners]; [shape] wins over it.
  final WidgetStateProperty<BorderRadiusGeometry?>? borderRadius;

  /// The step of the design system's corner scale for each corner, so that it
  /// follows the theme. Start and end swap in right-to-left. [shape] and
  /// [borderRadius] win over it.
  final WidgetStateProperty<RawCorners?>? corners;

  /// The space between the border and the content.
  final WidgetStateProperty<EdgeInsetsGeometry?>? padding;

  /// The smallest size of what is drawn.
  final WidgetStateProperty<Size?>? minimumSize;

  /// The largest size of what is drawn; [Size.infinite] or null for no limit.
  final WidgetStateProperty<Size?>? maximumSize;

  /// The size of what is drawn, kept between [minimumSize] and [maximumSize],
  /// as `ButtonStyle.fixedSize`. An infinite side is ignored.
  final WidgetStateProperty<Size?>? fixedSize;

  /// Where the content stands, in every state.
  final AlignmentGeometry? alignment;

  /// The text style, merged over the design system's. Its colour comes from
  /// [foregroundColor].
  final WidgetStateProperty<TextStyle?>? textStyle;

  /// The size of icons.
  final WidgetStateProperty<double?>? iconSize;

  /// The mouse cursor.
  final WidgetStateProperty<MouseCursor?>? mouseCursor;

  /// How strong the design system's own depth or shadow is: 1 as designed, 0
  /// flat. Each design system says what it changes. [shadows] wins over it.
  final WidgetStateProperty<double?>? depth;

  /// Your own shadows, in place of the design system's; they win over [depth].
  final WidgetStateProperty<List<BoxShadow>?>? shadows;

  /// The smallest tap target, in every state. [Size.zero] adds nothing round
  /// what is drawn; null uses the nearest `RawTapTargetScope`.
  final Size? tapTargetSize;

  /// How it moves between states; null uses the design system's own. With
  /// motion switched off ([RawMotionScope.of]) it changes at once.
  final RawMotion? motion;

  /// Draws behind the content, within the outline's box.
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Draws in front of or round the content, which is its child.
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// The properties that only this design system has, each under its
  /// [RawStyleSlot].
  final Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>> slots;

  /// Whether every property is null.
  bool get isEmpty => _slots.every((slot) => slot == null) && slots.isEmpty;

  /// The value of [slot] for [states], or [fallback].
  static Color resolve(
    WidgetStateProperty<Color?>? slot,
    Set<WidgetState> states,
    Color fallback,
  ) => slot?.resolve(states) ?? fallback;

  /// The value of [slot] for [states] from the first of [layers] that has one;
  /// null when none has.
  ///
  /// ```dart
  /// final fill =
  ///     RawStyle.first([style, themed], (s) => s.backgroundColor, states) ??
  ///     const Color(0xFFFFFFFF);
  /// ```
  static T? first<T>(
    Iterable<RawStyle?> layers,
    WidgetStateProperty<T?>? Function(RawStyle style) slot,
    Set<WidgetState> states,
  ) {
    for (final layer in layers) {
      if (layer == null) continue;
      final value = slot(layer)?.resolve(states);
      if (value != null) return value;
    }
    return null;
  }

  /// A copy with the given properties replaced.
  RawStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<Color?>? sideColor,
    WidgetStateProperty<Color?>? overlayColor,
    WidgetStateProperty<BorderSide?>? side,
    WidgetStateProperty<OutlinedBorder?>? shape,
    WidgetStateProperty<BorderRadiusGeometry?>? borderRadius,
    WidgetStateProperty<RawCorners?>? corners,
    WidgetStateProperty<EdgeInsetsGeometry?>? padding,
    WidgetStateProperty<Size?>? minimumSize,
    WidgetStateProperty<Size?>? maximumSize,
    WidgetStateProperty<Size?>? fixedSize,
    AlignmentGeometry? alignment,
    WidgetStateProperty<TextStyle?>? textStyle,
    WidgetStateProperty<double?>? iconSize,
    WidgetStateProperty<MouseCursor?>? mouseCursor,
    WidgetStateProperty<double?>? depth,
    WidgetStateProperty<List<BoxShadow>?>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
    Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>>? slots,
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? edge,
    @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? overlay,
  }) => RawStyle(
    backgroundColor: backgroundColor ?? fill ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? foreground ?? this.foregroundColor,
    iconColor: iconColor ?? this.iconColor,
    sideColor: sideColor ?? edge ?? this.sideColor,
    overlayColor: overlayColor ?? overlay ?? this.overlayColor,
    side: side ?? this.side,
    shape: shape ?? this.shape,
    borderRadius: borderRadius ?? this.borderRadius,
    corners: corners ?? this.corners,
    padding: padding ?? this.padding,
    minimumSize: minimumSize ?? this.minimumSize,
    maximumSize: maximumSize ?? this.maximumSize,
    fixedSize: fixedSize ?? this.fixedSize,
    alignment: alignment ?? this.alignment,
    textStyle: textStyle ?? this.textStyle,
    iconSize: iconSize ?? this.iconSize,
    mouseCursor: mouseCursor ?? this.mouseCursor,
    depth: depth ?? this.depth,
    shadows: shadows ?? this.shadows,
    tapTargetSize: tapTargetSize ?? this.tapTargetSize,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
    slots: slots ?? this.slots,
  );

  /// This style, with [other]'s value where a property here is null, as
  /// `ButtonStyle.merge`. [RawStyle.layered] also looks inside a property,
  /// state by state.
  RawStyle merge(RawStyle? other) {
    if (other == null) return this;
    return copyWith(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      iconColor: iconColor ?? other.iconColor,
      sideColor: sideColor ?? other.sideColor,
      overlayColor: overlayColor ?? other.overlayColor,
      side: side ?? other.side,
      shape: shape ?? other.shape,
      borderRadius: borderRadius ?? other.borderRadius,
      corners: corners ?? other.corners,
      padding: padding ?? other.padding,
      minimumSize: minimumSize ?? other.minimumSize,
      maximumSize: maximumSize ?? other.maximumSize,
      fixedSize: fixedSize ?? other.fixedSize,
      alignment: alignment ?? other.alignment,
      textStyle: textStyle ?? other.textStyle,
      iconSize: iconSize ?? other.iconSize,
      mouseCursor: mouseCursor ?? other.mouseCursor,
      depth: depth ?? other.depth,
      shadows: shadows ?? other.shadows,
      tapTargetSize: tapTargetSize ?? other.tapTargetSize,
      motion: motion ?? other.motion,
      backgroundBuilder: backgroundBuilder ?? other.backgroundBuilder,
      foregroundBuilder: foregroundBuilder ?? other.foregroundBuilder,
      slots: {...other.slots, ...slots},
    );
  }

  /// A style between [a] and [b], as `ButtonStyle.lerp`. Corner steps, cursors,
  /// builders and a value that only one of them has switch halfway.
  static RawStyle? lerp(RawStyle? a, RawStyle? b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    T? either<T>(T? x, T? y, T Function(T, T) f) =>
        x == null || y == null ? (t < .5 ? x : y) : f(x, y);
    WidgetStateProperty<T?>? l<T>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T Function(T, T) f,
    ) => WidgetStateProperty.lerp<T?>(x, y, t, (p, q, t) => either<T>(p, q, f));
    Color color(Color x, Color y) => Color.lerp(x, y, t)!;
    return RawStyle(
      backgroundColor: l<Color>(a?.backgroundColor, b?.backgroundColor, color),
      foregroundColor: l<Color>(a?.foregroundColor, b?.foregroundColor, color),
      iconColor: l<Color>(a?.iconColor, b?.iconColor, color),
      sideColor: l<Color>(a?.sideColor, b?.sideColor, color),
      overlayColor: l<Color>(a?.overlayColor, b?.overlayColor, color),
      side: l<BorderSide>(a?.side, b?.side, (x, y) => BorderSide.lerp(x, y, t)),
      shape: l<OutlinedBorder>(
        a?.shape,
        b?.shape,
        (x, y) => OutlinedBorder.lerp(x, y, t)!,
      ),
      borderRadius: l<BorderRadiusGeometry>(
        a?.borderRadius,
        b?.borderRadius,
        (x, y) => BorderRadiusGeometry.lerp(x, y, t)!,
      ),
      corners: t < .5 ? a?.corners : b?.corners,
      padding: l<EdgeInsetsGeometry>(
        a?.padding,
        b?.padding,
        (x, y) => EdgeInsetsGeometry.lerp(x, y, t)!,
      ),
      minimumSize: l<Size>(
        a?.minimumSize,
        b?.minimumSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      maximumSize: l<Size>(
        a?.maximumSize,
        b?.maximumSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      fixedSize: l<Size>(
        a?.fixedSize,
        b?.fixedSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      alignment: either<AlignmentGeometry>(
        a?.alignment,
        b?.alignment,
        (x, y) => AlignmentGeometry.lerp(x, y, t)!,
      ),
      textStyle: l<TextStyle>(
        a?.textStyle,
        b?.textStyle,
        (x, y) => TextStyle.lerp(x, y, t)!,
      ),
      iconSize: l<double>(
        a?.iconSize,
        b?.iconSize,
        (x, y) => lerpDouble(x, y, t)!,
      ),
      mouseCursor: t < .5 ? a?.mouseCursor : b?.mouseCursor,
      depth: l<double>(a?.depth, b?.depth, (x, y) => lerpDouble(x, y, t)!),
      shadows: l<List<BoxShadow>>(
        a?.shadows,
        b?.shadows,
        (x, y) => BoxShadow.lerpList(x, y, t)!,
      ),
      tapTargetSize: either<Size>(
        a?.tapTargetSize,
        b?.tapTargetSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      motion: RawMotion.lerp(a?.motion, b?.motion, t),
      backgroundBuilder: t < .5 ? a?.backgroundBuilder : b?.backgroundBuilder,
      foregroundBuilder: t < .5 ? a?.foregroundBuilder : b?.foregroundBuilder,
      slots: {
        for (final key in {...?a?.slots.keys, ...?b?.slots.keys})
          key: WidgetStateProperty.resolveWith(
            (states) => key._lerp(
              a?.slots[key]?.resolve(states),
              b?.slots[key]?.resolve(states),
              t,
            ),
          ),
      },
    );
  }

  List<Object?> get _slots => [
    backgroundColor,
    foregroundColor,
    iconColor,
    sideColor,
    overlayColor,
    side,
    shape,
    borderRadius,
    corners,
    padding,
    minimumSize,
    maximumSize,
    fixedSize,
    alignment,
    textStyle,
    iconSize,
    mouseCursor,
    depth,
    shadows,
    tapTargetSize,
    motion,
    backgroundBuilder,
    foregroundBuilder,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is RawStyle &&
          listEquals(other._slots, _slots) &&
          mapEquals(other.slots, slots);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(_slots),
    Object.hashAllUnordered([
      for (final e in slots.entries) Object.hash(e.key, e.value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    void add<T>(String name, WidgetStateProperty<T?>? value) => properties.add(
      DiagnosticsProperty<WidgetStateProperty<T?>>(
        name,
        value,
        defaultValue: null,
      ),
    );
    add('backgroundColor', backgroundColor);
    add('foregroundColor', foregroundColor);
    add('iconColor', iconColor);
    add('sideColor', sideColor);
    add('overlayColor', overlayColor);
    add('side', side);
    add('shape', shape);
    add('borderRadius', borderRadius);
    add('corners', corners);
    add('padding', padding);
    add('minimumSize', minimumSize);
    add('maximumSize', maximumSize);
    add('fixedSize', fixedSize);
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>(
        'alignment',
        alignment,
        defaultValue: null,
      ),
    );
    add('textStyle', textStyle);
    add('iconSize', iconSize);
    add('mouseCursor', mouseCursor);
    add('depth', depth);
    add('shadows', shadows);
    properties
      ..add(
        DiagnosticsProperty<Size>(
          'tapTargetSize',
          tapTargetSize,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<RawStyleWidgetBuilder>.has(
          'backgroundBuilder',
          backgroundBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawStyleWidgetBuilder>.has(
          'foregroundBuilder',
          foregroundBuilder,
        ),
      )
      ..add(
        IterableProperty<String>(
          'slots',
          slots.isEmpty ? null : [for (final key in slots.keys) key.name],
          defaultValue: null,
        ),
      );
  }
}

/// Derives a component's hovered, focused, pressed and disabled colours from
/// one colour, for [RawStyle.from].
///
/// Use [RawStateTones.layer], Material's way, or [RawStateTones.tone], or
/// extend this for a rule of your own.
///
/// ```dart
/// const RawStateTones.tone(
///   hovered: 3,
///   pressed: 6,
/// ).fill(const Color(0xFF2563EB), {WidgetState.pressed})
/// ```
///
/// {@category Styles & themes}
abstract class RawStateTones {
  /// For subclasses.
  const RawStateTones();

  /// Material's way: a layer of the foreground colour over the background, at
  /// the opacity [hovered] (8 %), [focused] (10 %) or [pressed] (10 %).
  /// Disabled, the background has the opacity [disabledFill] (12 %) and the
  /// foreground [disabledForeground] (38 %).
  const factory RawStateTones.layer({
    double hovered,
    double focused,
    double pressed,
    double disabledFill,
    double disabledForeground,
  }) = _LayerTones;

  /// Changes the background itself: a dark one gets lighter and a light one
  /// darker, by [hovered] (4), [focused] (6) or [pressed] (8) steps of its HCT
  /// tone, which runs from 0 to 100. Disabled, the background has the opacity
  /// [disabledFill] (12 %) and the foreground [disabledForeground] (38 %).
  const factory RawStateTones.tone({
    double hovered,
    double focused,
    double pressed,
    double disabledFill,
    double disabledForeground,
  }) = _HctTones;

  /// The background colour in [states], from [base], its normal colour.
  Color fill(Color base, Set<WidgetState> states);

  /// The colour of text, icons or a border in [states], from [base], its normal
  /// colour.
  Color foreground(Color base, Set<WidgetState> states);

  /// The colour laid over the background in [states], from the [foreground]
  /// colour; null for none.
  Color? overlay(Color foreground, Set<WidgetState> states);
}

Color _alpha(Color color, double factor) =>
    color.withValues(alpha: color.a * factor);

final class _LayerTones extends RawStateTones {
  const _LayerTones({
    this.hovered = .08,
    this.focused = .10,
    this.pressed = .10,
    this.disabledFill = .12,
    this.disabledForeground = .38,
  });

  final double hovered, focused, pressed, disabledFill, disabledForeground;

  @override
  Color fill(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? _alpha(base, disabledFill) : base;

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? _alpha(base, disabledForeground)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) {
      return _alpha(foreground, pressed);
    }
    if (states.contains(WidgetState.hovered)) {
      return _alpha(foreground, hovered);
    }
    if (states.contains(WidgetState.focused)) {
      return _alpha(foreground, focused);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is _LayerTones &&
      other.hovered == hovered &&
      other.focused == focused &&
      other.pressed == pressed &&
      other.disabledFill == disabledFill &&
      other.disabledForeground == disabledForeground;

  @override
  int get hashCode =>
      Object.hash(hovered, focused, pressed, disabledFill, disabledForeground);

  @override
  String toString() =>
      'RawStateTones.layer($hovered, $focused, $pressed, $disabledFill, '
      '$disabledForeground)';
}

final class _HctTones extends RawStateTones {
  const _HctTones({
    this.hovered = 4,
    this.focused = 6,
    this.pressed = 8,
    this.disabledFill = .12,
    this.disabledForeground = .38,
  });

  final double hovered, focused, pressed, disabledFill, disabledForeground;

  @override
  Color fill(Color base, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return _alpha(base, disabledFill);
    }
    var step = 0.0;
    if (states.contains(WidgetState.hovered)) step = hovered;
    if (states.contains(WidgetState.focused) && focused > step) step = focused;
    if (states.contains(WidgetState.pressed) && pressed > step) step = pressed;
    if (step == 0) return base;
    final hct = Hct.fromInt(base.withValues(alpha: 1).toARGB32());
    final to = (hct.tone < 50 ? hct.tone + step : hct.tone - step).clamp(
      0.0,
      100.0,
    );
    return Color(Hct.from(hct.hue, hct.chroma, to).toInt())
        .withValues(alpha: base.a);
  }

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? _alpha(base, disabledForeground)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;

  @override
  bool operator ==(Object other) =>
      other is _HctTones &&
      other.hovered == hovered &&
      other.focused == focused &&
      other.pressed == pressed &&
      other.disabledFill == disabledFill &&
      other.disabledForeground == disabledForeground;

  @override
  int get hashCode =>
      Object.hash(hovered, focused, pressed, disabledFill, disabledForeground);

  @override
  String toString() =>
      'RawStateTones.tone($hovered, $focused, $pressed, $disabledFill, '
      '$disabledForeground)';
}

/// Reads a component's styles for its current states: its own `style` first,
/// then its component theme. Each getter is null when neither has a value.
///
/// ```dart
/// final look = RawStyleOf([style, themed], states);
/// final fill = look.backgroundColor ?? const Color(0xFFFFFFFF);
/// ```
///
/// {@category Styles & themes}
@immutable
class RawStyleOf {
  /// Reads [layers] for [states].
  const RawStyleOf(this.layers, this.states);

  /// The styles; the first with a value wins.
  final List<RawStyle?> layers;

  /// The component's states.
  final Set<WidgetState> states;

  T? _first<T>(WidgetStateProperty<T?>? Function(RawStyle s) slot) =>
      RawStyle.first(layers, slot, states);

  T? _given<T>(T? Function(RawStyle s) slot) {
    for (final layer in layers) {
      if (layer == null) continue;
      final value = slot(layer);
      if (value != null) return value;
    }
    return null;
  }

  /// The background colour.
  Color? get backgroundColor => _first((s) => s.backgroundColor);

  /// The colour of text and icons.
  Color? get foregroundColor => _first((s) => s.foregroundColor);

  /// The colour of icons; null uses [foregroundColor].
  Color? get iconColor => _first((s) => s.iconColor);

  /// The border's colour.
  Color? get sideColor => _first((s) => s.sideColor);

  /// The old name of [backgroundColor].
  @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
  Color? get fill => backgroundColor;

  /// The old name of [foregroundColor].
  @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
  Color? get foreground => foregroundColor;

  /// The old name of [sideColor].
  @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
  Color? get edge => sideColor;

  /// The old name of [overlayColor].
  @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get overlay => overlayColor;

  /// The whole border.
  BorderSide? get side => _first((s) => s.side);

  /// The outline.
  OutlinedBorder? get shape => _first((s) => s.shape);

  /// The radius of each corner.
  BorderRadiusGeometry? get borderRadius => _first((s) => s.borderRadius);

  /// The step of the corner scale for each corner.
  RawCorners? get corners => _first((s) => s.corners);

  /// The space round the content, for [direction].
  EdgeInsets? padding(TextDirection direction) =>
      _first((s) => s.padding)?.resolve(direction);

  /// The smallest size of what is drawn.
  Size? get minimumSize => _first((s) => s.minimumSize);

  /// The largest size of what is drawn.
  Size? get maximumSize => _first((s) => s.maximumSize);

  /// The size of what is drawn.
  Size? get fixedSize => _first((s) => s.fixedSize);

  /// Where the content stands.
  AlignmentGeometry? get alignment => _given((s) => s.alignment);

  /// The text style.
  TextStyle? get textStyle => _first((s) => s.textStyle);

  /// The size of icons.
  double? get iconSize => _first((s) => s.iconSize);

  /// The mouse cursor.
  MouseCursor? get mouseCursor => _first((s) => s.mouseCursor);

  /// How strong the design system's own depth is; 1 as designed.
  double? get depth => _first((s) => s.depth);

  /// Your own shadows, which win over [depth].
  List<BoxShadow>? get shadows => _first((s) => s.shadows);

  /// The smallest tap target.
  Size? get tapTargetSize => _given((s) => s.tapTargetSize);

  /// How it moves between states.
  RawMotion? get motion => _given((s) => s.motion);

  /// Draws behind the content.
  RawStyleWidgetBuilder? get backgroundBuilder =>
      _given((s) => s.backgroundBuilder);

  /// Draws in front of the content.
  RawStyleWidgetBuilder? get foregroundBuilder =>
      _given((s) => s.foregroundBuilder);

  /// The value of the design system's own property [key].
  T? slot<T>(RawStyleSlot<T> key) =>
      key._cast(RawStyle.first(layers, (s) => s.slots[key], states));

  /// The overlay colour for any states; null when no style has one.
  WidgetStateProperty<Color?>? get overlayColor =>
      layers.any((l) => l?.overlayColor != null)
      ? WidgetStateProperty.resolveWith(
          (states) => RawStyle.first(layers, (s) => s.overlayColor, states),
        )
      : null;

  /// The same styles, read for other [states].
  RawStyleOf at(Set<WidgetState> states) => RawStyleOf(layers, states);

  /// The outline for any states; [fallback] where no style has one.
  WidgetStateProperty<OutlinedBorder?> shapes(OutlinedBorder? fallback) =>
      WidgetStateProperty.resolveWith((states) => at(states).shape ?? fallback);

  /// The values for [states] as a style that no longer changes, so that a row
  /// can draw a control inside it in the row's own states.
  RawStyle freeze() {
    WidgetStateProperty<T?>? fixed<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll(value);
    return RawStyle(
      backgroundColor: fixed(backgroundColor),
      foregroundColor: fixed(foregroundColor),
      iconColor: fixed(iconColor),
      sideColor: fixed(sideColor),
      overlayColor: fixed(_first((s) => s.overlayColor)),
      side: fixed(side),
      shape: fixed(shape),
      borderRadius: fixed(borderRadius),
      corners: fixed(corners),
      padding: fixed(_first((s) => s.padding)),
      minimumSize: fixed(minimumSize),
      maximumSize: fixed(maximumSize),
      fixedSize: fixed(fixedSize),
      alignment: alignment,
      textStyle: fixed(textStyle),
      iconSize: fixed(iconSize),
      mouseCursor: fixed(mouseCursor),
      depth: fixed(depth),
      shadows: fixed(shadows),
      tapTargetSize: tapTargetSize,
      motion: motion,
      backgroundBuilder: backgroundBuilder,
      foregroundBuilder: foregroundBuilder,
      slots: {
        for (final key in {for (final l in layers) ...?l?.slots.keys})
          if (RawStyle.first(layers, (s) => s.slots[key], states)
              case final value?)
            key: WidgetStatePropertyAll<Object?>(value),
      },
    );
  }
}
