/// The options of a Civic theme: the edge of buttons, the underline of links,
/// motion and icons.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The solid edge at the bottom of a button, onto which the button sinks when
/// pressed.
///
/// ```dart
/// final flat = CivicThemeData.light().copyWith(edge: CivicEdge.flat);
/// ```
@immutable
class CivicEdge with Diagnosticable {
  /// An edge of [depth] in [color].
  const CivicEdge({this.depth = 4, this.color, this.sinks = true});

  /// No edge.
  static const CivicEdge flat = CivicEdge(depth: 0);

  /// The height of the edge; 0 for none. The `depth` of a component's style
  /// wins over it.
  final double depth;

  /// The colour; when null, the one of each button:
  /// [CivicThemeData.buttonEdge], [CivicThemeData.secondaryEdge] or
  /// [CivicThemeData.destructiveEdge].
  final Color? color;

  /// Whether the button sinks onto the edge when pressed. When false, only its
  /// colour changes.
  final bool sinks;

  /// A copy with the given values replaced.
  CivicEdge copyWith({double? depth, Color? color, bool? sinks}) => CivicEdge(
    depth: depth ?? this.depth,
    color: color ?? this.color,
    sinks: sinks ?? this.sinks,
  );

  /// Between [a] and [b].
  static CivicEdge lerp(CivicEdge a, CivicEdge b, double t) {
    if (identical(a, b)) return a;
    return CivicEdge(
      depth: lerpDouble(a.depth, b.depth, t)!,
      color: Color.lerp(a.color, b.color, t),
      sinks: t < 0.5 ? a.sinks : b.sinks,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicEdge &&
      other.depth == depth &&
      other.color == color &&
      other.sinks == sinks;

  @override
  int get hashCode => Object.hash(depth, color, sinks);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('depth', depth, defaultValue: 4.0))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(FlagProperty('sinks', value: sinks, ifFalse: 'stays'));
  }
}

/// When a link is underlined.
enum CivicUnderlineShow {
  /// Always, the default.
  always,

  /// Only while hovered or pressed, for links that aren't in a text.
  hover,
}

/// How the tabs of a [CivicTabBar] look.
enum CivicTabForm {
  /// As links, with a bar under the selected one; the default.
  underlined,

  /// As boxes, with the selected one filled.
  boxed,
}

/// How a [CivicTag] shows its tone.
enum CivicTagForm {
  /// A dark text on a pale colour, the default.
  tinted,

  /// A pale text on a dark colour.
  solid,
}

/// How links are underlined.
///
/// ```dart
/// final quiet = CivicThemeData.light().copyWith(
///   underline: const CivicUnderline(thickness: 1, show: CivicUnderlineShow.hover),
/// );
/// ```
@immutable
class CivicUnderline with Diagnosticable {
  /// An underline.
  const CivicUnderline({
    this.thickness = 1.2,
    this.hoverThickness = 3,
    this.style = TextDecorationStyle.solid,
    this.show = CivicUnderlineShow.always,
  });

  /// The thickness, as a [TextStyle.decorationThickness].
  final double thickness;

  /// The thickness while hovered or pressed.
  final double hoverThickness;

  /// The kind of line. In a right-to-left language it is always solid.
  final TextDecorationStyle style;

  /// When the line is shown.
  final CivicUnderlineShow show;

  /// The thickness between [thickness] and [hoverThickness], with [hover] from
  /// 0 to 1.
  double thicknessAt(double hover) =>
      thickness + (hoverThickness - thickness) * hover;

  /// The colour of the line, with [hover] from 0 to 1. Transparent at 0 for
  /// [CivicUnderlineShow.hover].
  Color colorAt(Color color, double hover) => show == CivicUnderlineShow.always
      ? color
      : color.withValues(alpha: color.a * hover.clamp(0.0, 1.0));

  /// A copy with the given values replaced.
  CivicUnderline copyWith({
    double? thickness,
    double? hoverThickness,
    TextDecorationStyle? style,
    CivicUnderlineShow? show,
  }) => CivicUnderline(
    thickness: thickness ?? this.thickness,
    hoverThickness: hoverThickness ?? this.hoverThickness,
    style: style ?? this.style,
    show: show ?? this.show,
  );

  /// Between [a] and [b].
  static CivicUnderline lerp(CivicUnderline a, CivicUnderline b, double t) {
    if (identical(a, b)) return a;
    return CivicUnderline(
      thickness: lerpDouble(a.thickness, b.thickness, t)!,
      hoverThickness: lerpDouble(a.hoverThickness, b.hoverThickness, t)!,
      style: t < 0.5 ? a.style : b.style,
      show: t < 0.5 ? a.show : b.show,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicUnderline &&
      other.thickness == thickness &&
      other.hoverThickness == hoverThickness &&
      other.style == style &&
      other.show == show;

  @override
  int get hashCode => Object.hash(thickness, hoverThickness, style, show);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('thickness', thickness, defaultValue: 1.2))
      ..add(DoubleProperty('hoverThickness', hoverThickness, defaultValue: 3.0))
      ..add(
        EnumProperty<TextDecorationStyle>(
          'style',
          style,
          defaultValue: TextDecorationStyle.solid,
        ),
      )
      ..add(
        EnumProperty<CivicUnderlineShow>(
          'show',
          show,
          defaultValue: CivicUnderlineShow.always,
        ),
      );
  }
}

/// What moves, for [CivicMotion.of].
enum CivicMotionRole {
  /// A button that is pressed.
  press,

  /// The focus that appears.
  focus,

  /// A control that changes, such as a switch.
  state,

  /// A panel, dialog or menu that opens or closes.
  panel,
}

/// How the components move. [none] turns animations off.
///
/// ```dart
/// final still = CivicThemeData.light().copyWith(motion: CivicMotion.none);
/// ```
@immutable
class CivicMotion with Diagnosticable {
  /// Motion with the given values.
  const CivicMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.focus = const RawMotion.spring(dampingRatio: 1, stiffness: 6000),
    this.state = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
  });

  /// The default.
  static const CivicMotion standard = CivicMotion();

  /// No animations.
  static const CivicMotion none = CivicMotion(
    press: RawMotion.none,
    focus: RawMotion.none,
    state: RawMotion.none,
    panel: RawMotion.none,
  );

  /// For a button that is pressed.
  final RawMotion press;

  /// For the focus that appears.
  final RawMotion focus;

  /// For a control that changes, such as a switch.
  final RawMotion state;

  /// For a panel, dialog or menu that opens or closes.
  final RawMotion panel;

  /// The motion for [role].
  RawMotion of(CivicMotionRole role) => switch (role) {
    CivicMotionRole.press => press,
    CivicMotionRole.focus => focus,
    CivicMotionRole.state => state,
    CivicMotionRole.panel => panel,
  };

  /// A copy with the given values replaced.
  CivicMotion copyWith({
    RawMotion? press,
    RawMotion? focus,
    RawMotion? state,
    RawMotion? panel,
  }) => CivicMotion(
    press: press ?? this.press,
    focus: focus ?? this.focus,
    state: state ?? this.state,
    panel: panel ?? this.panel,
  );

  /// Between [a] and [b].
  static CivicMotion lerp(CivicMotion a, CivicMotion b, double t) {
    if (identical(a, b)) return a;
    return CivicMotion(
      press: RawMotion.lerp(a.press, b.press, t)!,
      focus: RawMotion.lerp(a.focus, b.focus, t)!,
      state: RawMotion.lerp(a.state, b.state, t)!,
      panel: RawMotion.lerp(a.panel, b.panel, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicMotion &&
      other.press == press &&
      other.focus == focus &&
      other.state == state &&
      other.panel == panel;

  @override
  int get hashCode => Object.hash(press, focus, state, panel);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('focus', focus))
      ..add(DiagnosticsProperty<RawMotion>('state', state))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel));
  }
}

/// [motion] as a spring.
({double dampingRatio, double stiffness}) civicSpringOf(RawMotion motion) =>
    switch (motion) {
      RawSpringMotion(:final dampingRatio, :final stiffness) => (
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      ),
      RawTimedMotion(:final duration) when duration > Duration.zero => (
        dampingRatio: 1,
        // Critically damped, (1 + wt)e^-wt falls under a thousandth at
        // wt = 9.23: w = 9.23 / seconds, k = w^2.
        stiffness: _settle * _settle / _seconds(duration) / _seconds(duration),
      ),
      _ => (dampingRatio: 1, stiffness: 1e12),
    };

const double _settle = 9.23;

double _seconds(Duration d) =>
    d.inMicroseconds / Duration.microsecondsPerSecond;

/// The icons of the components, from Lucide. To use your own, set
/// [CivicThemeData.glyphs] with `copyWith(glyphs: RawGlyphs({RawGlyph.close:
/// (context) => ...}))`.
abstract final class CivicGlyphs {
  /// An icon for every role.
  static const RawGlyphs roles = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsisVertical,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendarDays,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  });
}
