/// The style of a component, and how styles are combined.
///
/// ```dart
/// final data = ExpressiveThemeData.baseline().copyWith(
///   chipTheme: ExpressiveComponentThemeData(
///     backgroundColor: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.selected)
///           ? const Color(0xFFFFD8E4)
///           : null,
///     ),
///   ),
/// );
/// ```
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The style of a component: its colours, border, shape, sizes and text, for
/// each state it is in.
///
/// Give it to one component as its `style`, or to all of a kind in the
/// [ExpressiveThemeData]. What is null keeps Material's own value.
///
/// A component uses `backgroundColor`, `foregroundColor`, `outline`,
/// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
/// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
/// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
/// `backgroundBuilder` and `foregroundBuilder`. Where it uses others, its
/// `style` says so.
///
/// ```dart
/// const style = ExpressiveComponentThemeData(
///   backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
///   shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
/// );
/// ```
@immutable
class ExpressiveComponentThemeData with Diagnosticable {
  /// A style with the given values; the others are null.
  const ExpressiveComponentThemeData({
    this.backgroundColor,
    this.foregroundColor,
    this.outline,
    this.overlayColor,
    this.side,
    this.shape,
    this.corners,
    this.padding,
    this.minimumSize,
    this.textStyle,
    this.iconSize,
    this.iconColor,
    this.borderRadius,
    this.maximumSize,
    this.fixedSize,
    this.alignment,
    this.mouseCursor,
    this.elevation,
    this.shadows,
    this.tapTargetSize,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
  });

  /// One style from several [layers], the first being the strongest.
  ///
  /// For each state, a value comes from the first style that has one for it.
  /// [merge] compares whole properties instead.
  ///
  /// ```dart
  /// final pressedOnly = ExpressiveComponentThemeData(
  ///   backgroundColor: WidgetStateProperty.resolveWith(
  ///     (states) => states.contains(WidgetState.pressed)
  ///         ? const Color(0xff4f378b)
  ///         : null,
  ///   ),
  /// );
  /// final style = ExpressiveComponentThemeData.layered([
  ///   pressedOnly,
  ///   const ExpressiveComponentThemeData(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
  ///   ),
  /// ]);
  /// ```
  factory ExpressiveComponentThemeData.layered(
    List<ExpressiveComponentThemeData?> layers,
  ) {
    final source = layers.whereType<ExpressiveComponentThemeData>().toList(
      growable: false,
    );
    if (source.isEmpty) return const ExpressiveComponentThemeData();
    if (source.length == 1) return source.single;
    WidgetStateProperty<T?>? combine<T>(
      WidgetStateProperty<T?>? Function(ExpressiveComponentThemeData) slot,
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

    // A property that holds for every state: the first layer's that gives one.
    T? first<T>(T? Function(ExpressiveComponentThemeData) slot) {
      for (final layer in source) {
        final value = slot(layer);
        if (value != null) return value;
      }
      return null;
    }

    return ExpressiveComponentThemeData(
      backgroundColor: combine((s) => s.backgroundColor),
      foregroundColor: combine((s) => s.foregroundColor),
      outline: combine((s) => s.outline),
      overlayColor: combine((s) => s.overlayColor),
      side: combine((s) => s.side),
      shape: combine((s) => s.shape),
      corners: combine((s) => s.corners),
      padding: combine((s) => s.padding),
      minimumSize: combine((s) => s.minimumSize),
      textStyle: combine((s) => s.textStyle),
      iconSize: combine((s) => s.iconSize),
      iconColor: combine((s) => s.iconColor),
      borderRadius: combine((s) => s.borderRadius),
      maximumSize: combine((s) => s.maximumSize),
      fixedSize: combine((s) => s.fixedSize),
      alignment: first((s) => s.alignment),
      mouseCursor: combine((s) => s.mouseCursor),
      elevation: combine((s) => s.elevation),
      shadows: combine((s) => s.shadows),
      tapTargetSize: first((s) => s.tapTargetSize),
      motion: first((s) => s.motion),
      backgroundBuilder: first((s) => s.backgroundBuilder),
      foregroundBuilder: first((s) => s.foregroundBuilder),
    );
  }

  /// The background colour.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// The colour of the text and the icons.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// The colour of the border, when there is no [side].
  final WidgetStateProperty<Color?>? outline;

  /// The colour over the background while it is hovered, focused or pressed.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The border. A disabled component shows it weaker, unless it resolves
  /// another one for [WidgetState.disabled].
  final WidgetStateProperty<BorderSide?>? side;

  /// The outline. It comes before [corners] and [borderRadius].
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// The step for each corner; one that is null keeps the component's own.
  final WidgetStateProperty<RawCorners?>? corners;

  /// The space around the content.
  final WidgetStateProperty<EdgeInsetsGeometry?>? padding;

  /// The least size. The tap target can be larger.
  final WidgetStateProperty<Size?>? minimumSize;

  /// The style of the text.
  final WidgetStateProperty<TextStyle?>? textStyle;

  /// The size of the icons.
  final WidgetStateProperty<double?>? iconSize;

  /// The colour of the icons; that of [foregroundColor] when null.
  final WidgetStateProperty<Color?>? iconColor;

  /// The radius of each corner. It comes before [corners], and [shape] before
  /// it.
  final WidgetStateProperty<BorderRadiusGeometry?>? borderRadius;

  /// The largest size; null has no limit.
  final WidgetStateProperty<Size?>? maximumSize;

  /// The size, within [minimumSize] and [maximumSize]. An infinite side keeps
  /// the least size there.
  final WidgetStateProperty<Size?>? fixedSize;

  /// Where the content is in a component that is larger than it.
  final AlignmentGeometry? alignment;

  /// The mouse cursor.
  final WidgetStateProperty<MouseCursor?>? mouseCursor;

  /// The height of the shadow. [shadows] come before it.
  final WidgetStateProperty<double?>? elevation;

  /// The shadows, in place of those of [elevation].
  final WidgetStateProperty<List<BoxShadow>?>? shadows;

  /// The least size of the tap target; 48 by 48 when null. [Size.zero] makes it
  /// as large as the component.
  final Size? tapTargetSize;

  /// How it moves between its states; the theme's motion when null.
  ///
  /// [RawMotion.none] stops it. With Reduce Motion on, it is always reduced.
  final RawMotion? motion;

  /// Builds something behind the content, over the background colour.
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Builds something over or around the content, which it gets as `child`.
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// Whether every value is null.
  bool get isEmpty =>
      backgroundColor == null &&
      foregroundColor == null &&
      outline == null &&
      overlayColor == null &&
      side == null &&
      shape == null &&
      corners == null &&
      padding == null &&
      minimumSize == null &&
      textStyle == null &&
      iconSize == null &&
      iconColor == null &&
      borderRadius == null &&
      maximumSize == null &&
      fixedSize == null &&
      alignment == null &&
      mouseCursor == null &&
      elevation == null &&
      shadows == null &&
      tapTargetSize == null &&
      motion == null &&
      backgroundBuilder == null &&
      foregroundBuilder == null;

  /// The colour of [slot] for [states], or [fallback] when it has none.
  static Color resolve(
    WidgetStateProperty<Color?>? slot,
    Set<WidgetState> states,
    Color fallback,
  ) => slot?.resolve(states) ?? fallback;

  /// A copy with some of the values replaced.
  ExpressiveComponentThemeData copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? outline,
    WidgetStateProperty<Color?>? overlayColor,
    WidgetStateProperty<BorderSide?>? side,
    WidgetStateProperty<OutlinedBorder?>? shape,
    WidgetStateProperty<RawCorners?>? corners,
    WidgetStateProperty<EdgeInsetsGeometry?>? padding,
    WidgetStateProperty<Size?>? minimumSize,
    WidgetStateProperty<TextStyle?>? textStyle,
    WidgetStateProperty<double?>? iconSize,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<BorderRadiusGeometry?>? borderRadius,
    WidgetStateProperty<Size?>? maximumSize,
    WidgetStateProperty<Size?>? fixedSize,
    AlignmentGeometry? alignment,
    WidgetStateProperty<MouseCursor?>? mouseCursor,
    WidgetStateProperty<double?>? elevation,
    WidgetStateProperty<List<BoxShadow>?>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
  }) => ExpressiveComponentThemeData(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    outline: outline ?? this.outline,
    overlayColor: overlayColor ?? this.overlayColor,
    side: side ?? this.side,
    shape: shape ?? this.shape,
    corners: corners ?? this.corners,
    padding: padding ?? this.padding,
    minimumSize: minimumSize ?? this.minimumSize,
    textStyle: textStyle ?? this.textStyle,
    iconSize: iconSize ?? this.iconSize,
    iconColor: iconColor ?? this.iconColor,
    borderRadius: borderRadius ?? this.borderRadius,
    maximumSize: maximumSize ?? this.maximumSize,
    fixedSize: fixedSize ?? this.fixedSize,
    alignment: alignment ?? this.alignment,
    mouseCursor: mouseCursor ?? this.mouseCursor,
    elevation: elevation ?? this.elevation,
    shadows: shadows ?? this.shadows,
    tapTargetSize: tapTargetSize ?? this.tapTargetSize,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
  );

  /// This style, with the values of [other] where it has none.
  ///
  /// A property is kept or taken as a whole.
  /// [ExpressiveComponentThemeData.layered] does it for each state.
  ExpressiveComponentThemeData merge(ExpressiveComponentThemeData? other) {
    if (other == null) return this;
    return ExpressiveComponentThemeData(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      outline: outline ?? other.outline,
      overlayColor: overlayColor ?? other.overlayColor,
      side: side ?? other.side,
      shape: shape ?? other.shape,
      corners: corners ?? other.corners,
      padding: padding ?? other.padding,
      minimumSize: minimumSize ?? other.minimumSize,
      textStyle: textStyle ?? other.textStyle,
      iconSize: iconSize ?? other.iconSize,
      iconColor: iconColor ?? other.iconColor,
      borderRadius: borderRadius ?? other.borderRadius,
      maximumSize: maximumSize ?? other.maximumSize,
      fixedSize: fixedSize ?? other.fixedSize,
      alignment: alignment ?? other.alignment,
      mouseCursor: mouseCursor ?? other.mouseCursor,
      elevation: elevation ?? other.elevation,
      shadows: shadows ?? other.shadows,
      tapTargetSize: tapTargetSize ?? other.tapTargetSize,
      motion: motion ?? other.motion,
      backgroundBuilder: backgroundBuilder ?? other.backgroundBuilder,
      foregroundBuilder: foregroundBuilder ?? other.foregroundBuilder,
    );
  }

  /// The style between [a] and [b], where 0 is [a] and 1 is [b].
  static ExpressiveComponentThemeData lerp(
    ExpressiveComponentThemeData a,
    ExpressiveComponentThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.lerp<Color?>(
        a.backgroundColor,
        b.backgroundColor,
        t,
        Color.lerp,
      ),
      foregroundColor: WidgetStateProperty.lerp<Color?>(
        a.foregroundColor,
        b.foregroundColor,
        t,
        Color.lerp,
      ),
      outline: WidgetStateProperty.lerp<Color?>(
        a.outline,
        b.outline,
        t,
        Color.lerp,
      ),
      overlayColor: WidgetStateProperty.lerp<Color?>(
        a.overlayColor,
        b.overlayColor,
        t,
        Color.lerp,
      ),
      side: WidgetStateProperty.lerp<BorderSide?>(
        a.side,
        b.side,
        t,
        (a, b, t) => a == null || b == null
            ? (t < .5 ? a : b)
            : BorderSide.lerp(a, b, t),
      ),
      shape: WidgetStateProperty.lerp<OutlinedBorder?>(
        a.shape,
        b.shape,
        t,
        (a, b, t) => ShapeBorder.lerp(a, b, t) as OutlinedBorder?,
      ),
      corners: WidgetStateProperty.lerp<RawCorners?>(
        a.corners,
        b.corners,
        t,
        (a, b, t) => t < .5 ? a : b,
      ),
      padding: WidgetStateProperty.lerp<EdgeInsetsGeometry?>(
        a.padding,
        b.padding,
        t,
        EdgeInsetsGeometry.lerp,
      ),
      minimumSize: WidgetStateProperty.lerp<Size?>(
        a.minimumSize,
        b.minimumSize,
        t,
        Size.lerp,
      ),
      textStyle: WidgetStateProperty.lerp<TextStyle?>(
        a.textStyle,
        b.textStyle,
        t,
        TextStyle.lerp,
      ),
      iconSize: WidgetStateProperty.lerp<double?>(
        a.iconSize,
        b.iconSize,
        t,
        lerpDouble,
      ),
      iconColor: WidgetStateProperty.lerp<Color?>(
        a.iconColor,
        b.iconColor,
        t,
        Color.lerp,
      ),
      borderRadius: WidgetStateProperty.lerp<BorderRadiusGeometry?>(
        a.borderRadius,
        b.borderRadius,
        t,
        BorderRadiusGeometry.lerp,
      ),
      maximumSize: WidgetStateProperty.lerp<Size?>(
        a.maximumSize,
        b.maximumSize,
        t,
        Size.lerp,
      ),
      fixedSize: WidgetStateProperty.lerp<Size?>(
        a.fixedSize,
        b.fixedSize,
        t,
        Size.lerp,
      ),
      alignment: AlignmentGeometry.lerp(a.alignment, b.alignment, t),
      mouseCursor: t < .5 ? a.mouseCursor : b.mouseCursor,
      elevation: WidgetStateProperty.lerp<double?>(
        a.elevation,
        b.elevation,
        t,
        lerpDouble,
      ),
      shadows: WidgetStateProperty.lerp<List<BoxShadow>?>(
        a.shadows,
        b.shadows,
        t,
        BoxShadow.lerpList,
      ),
      tapTargetSize: Size.lerp(a.tapTargetSize, b.tapTargetSize, t),
      motion: t < .5 ? a.motion : b.motion,
      backgroundBuilder: t < .5 ? a.backgroundBuilder : b.backgroundBuilder,
      foregroundBuilder: t < .5 ? a.foregroundBuilder : b.foregroundBuilder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpressiveComponentThemeData &&
          other.backgroundColor == backgroundColor &&
          other.foregroundColor == foregroundColor &&
          other.outline == outline &&
          other.overlayColor == overlayColor &&
          other.side == side &&
          other.shape == shape &&
          other.corners == corners &&
          other.padding == padding &&
          other.minimumSize == minimumSize &&
          other.textStyle == textStyle &&
          other.iconSize == iconSize &&
          other.iconColor == iconColor &&
          other.borderRadius == borderRadius &&
          other.maximumSize == maximumSize &&
          other.fixedSize == fixedSize &&
          other.alignment == alignment &&
          other.mouseCursor == mouseCursor &&
          other.elevation == elevation &&
          other.shadows == shadows &&
          other.tapTargetSize == tapTargetSize &&
          other.motion == motion &&
          other.backgroundBuilder == backgroundBuilder &&
          other.foregroundBuilder == foregroundBuilder;

  @override
  int get hashCode => Object.hashAll([
    backgroundColor,
    foregroundColor,
    outline,
    overlayColor,
    side,
    shape,
    corners,
    padding,
    minimumSize,
    textStyle,
    iconSize,
    iconColor,
    borderRadius,
    maximumSize,
    fixedSize,
    alignment,
    mouseCursor,
    elevation,
    shadows,
    tapTargetSize,
    motion,
    backgroundBuilder,
    foregroundBuilder,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'backgroundColor',
        backgroundColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'foregroundColor',
        foregroundColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'outline',
        outline,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'overlayColor',
        overlayColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<BorderSide?>>(
        'side',
        side,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
        'shape',
        shape,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<RawCorners?>>(
        'corners',
        corners,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<EdgeInsetsGeometry?>>(
        'padding',
        padding,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'minimumSize',
        minimumSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<TextStyle?>>(
        'textStyle',
        textStyle,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<double?>>(
        'iconSize',
        iconSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'iconColor',
        iconColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<BorderRadiusGeometry?>>(
        'borderRadius',
        borderRadius,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'maximumSize',
        maximumSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'fixedSize',
        fixedSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>(
        'alignment',
        alignment,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<MouseCursor?>>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<double?>>(
        'elevation',
        elevation,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<List<BoxShadow>?>>(
        'shadows',
        shadows,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Size>(
        'tapTargetSize',
        tapTargetSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
    );
    properties.add(
      ObjectFlagProperty<RawStyleWidgetBuilder>.has(
        'backgroundBuilder',
        backgroundBuilder,
      ),
    );
    properties.add(
      ObjectFlagProperty<RawStyleWidgetBuilder>.has(
        'foregroundBuilder',
        foregroundBuilder,
      ),
    );
  }
}

/// The states of a component as a set.
Set<WidgetState> expressiveComponentStates({
  bool enabled = true,
  bool selected = false,
  bool focused = false,
  bool error = false,
}) => <WidgetState>{
  if (!enabled) WidgetState.disabled,
  if (selected) WidgetState.selected,
  if (focused) WidgetState.focused,
  if (error) WidgetState.error,
};
