import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawWidgetsLocalizations, RawWorkMark, RawWorkState;

import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/ring_painter.dart';
import '../../parts/timed.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';
import '../button/button.dart' show Fluent2IconPosition;

/// How strongly a [Fluent2LabelBadge] stands out.
enum Fluent2BadgeAppearance {
  /// A solid background, the default.
  filled,

  /// Only the text in the badge's colour.
  ghost,

  /// The text with a border.
  outline,

  /// A pale background with a border.
  tint,
}

/// A badge's colour.
enum Fluent2BadgeColor {
  /// The brand colour, the default.
  brand,

  /// Red, for an error or something urgent.
  danger,

  /// Black, or white in dark mode.
  important,

  /// Grey.
  informative,

  /// Dark orange, between warning and danger.
  severe,

  /// The colour of a surface, for a badge on a photo or on the brand colour.
  subtle,

  /// Green, for success.
  success,

  /// Yellow, for a warning.
  warning,
}

/// A badge's size. The two smallest are dots without text.
enum Fluent2BadgeSize {
  /// A dot of 6.
  tiny(6, 0, 6),

  /// A dot of 10.
  extraSmall(10, 0, 10),

  /// 16 tall.
  small(16, 4, 12),

  /// 20 tall, the default.
  medium(20, 6, 12),

  /// 24 tall.
  large(24, 6, 16),

  /// 32 tall.
  extraLarge(32, 8, 20);

  /// A size from its measures.
  const Fluent2BadgeSize(this.side, this.padding, this.glyph);

  /// The height and the least width.
  final double side;

  /// The space at each side.
  final double padding;

  /// The size of an icon.
  final double glyph;

  /// Whether it is a dot, which shows no text.
  bool get isDot => padding == 0;
}

/// A badge's corners.
enum Fluent2BadgeShape {
  /// Fully round, the default.
  circular,

  /// The theme's corners: 4 by default, 2 on small badges.
  rounded,

  /// Square corners.
  square,
}

/// The colours of a badge.
///
/// ```dart
/// Fluent2BadgeColors.of(context.fluent2Theme, Fluent2BadgeAppearance.tint, Fluent2BadgeColor.success)
/// ```
@immutable
final class Fluent2BadgeColors with Diagnosticable {
  /// The three colours.
  const Fluent2BadgeColors({
    required this.fill,
    required this.foreground,
    required this.stroke,
  });

  /// The background.
  final Color fill;

  /// The text and the icon.
  final Color foreground;

  /// The border; transparent for none.
  final Color stroke;

  /// The colours of a badge with [appearance] and [color].
  static Fluent2BadgeColors of(
    Fluent2ThemeData t,
    Fluent2BadgeAppearance appearance,
    Fluent2BadgeColor color,
  ) {
    final c = t.colors;
    final s = t.sharedColors;
    const none = Color(0x00000000);
    switch (appearance) {
      case Fluent2BadgeAppearance.filled:
        final (Color fill, Color ink) = switch (color) {
          Fluent2BadgeColor.brand => (
            c.brandBackground,
            c.neutralForegroundOnBrand,
          ),
          Fluent2BadgeColor.danger => (
            s.paletteRedBackground3,
            c.neutralForegroundOnBrand,
          ),
          Fluent2BadgeColor.important => (
            c.neutralForeground1,
            c.neutralBackground1,
          ),
          // Fluent's neutralBackground5 in its third ink. On a tinted ground
          // in light mode the well's step under the page's ground, so the badge
          // shows there as on a card (solid: a badge is worn over other
          // parts), its words a step darker than the third ink to read
          // there; in dark mode a step over the ground and a card.
          Fluent2BadgeColor.informative =>
            !fluent2OnTintedBackground(t)
                ? (c.neutralBackground5, c.neutralForeground3)
                : t.brightness == Brightness.dark
                ? (c.neutralBackground1Hover, c.neutralForeground3)
                : (
                    Color.alphaBlend(fluent2Well(t), fluent2SolidBackground(t)),
                    c.neutralForeground2,
                  ),
          Fluent2BadgeColor.severe => (
            s.paletteDarkOrangeBackground3,
            c.neutralForegroundOnBrand,
          ),
          Fluent2BadgeColor.subtle => (
            c.neutralBackground1,
            c.neutralForeground1,
          ),
          Fluent2BadgeColor.success => (
            s.paletteGreenBackground3,
            c.neutralForegroundOnBrand,
          ),
          Fluent2BadgeColor.warning => (
            s.paletteYellowBackground3,
            c.neutralForeground1Static,
          ),
        };
        return Fluent2BadgeColors(
          fill: fill,
          foreground: ink,
          stroke: c.transparentStroke,
        );
      case Fluent2BadgeAppearance.ghost:
        return Fluent2BadgeColors(
          fill: none,
          foreground: _pageInk(t, color),
          stroke: none,
        );
      case Fluent2BadgeAppearance.outline:
        final ink = _pageInk(t, color);
        final stroke = switch (color) {
          Fluent2BadgeColor.danger => s.paletteRedBorder2,
          Fluent2BadgeColor.important => c.neutralStrokeAccessible,
          Fluent2BadgeColor.informative => c.neutralStroke2,
          Fluent2BadgeColor.success => s.paletteGreenBorder2,
          _ => ink,
        };
        return Fluent2BadgeColors(fill: none, foreground: ink, stroke: stroke);
      case Fluent2BadgeAppearance.tint:
        final (Color fill, Color ink, Color stroke) = switch (color) {
          Fluent2BadgeColor.brand => (
            c.brandBackground2,
            c.brandForeground2,
            c.brandStroke2,
          ),
          Fluent2BadgeColor.danger => (
            s.paletteRedBackground1,
            s.paletteRedForeground1,
            s.paletteRedBorder1,
          ),
          Fluent2BadgeColor.important => (
            c.neutralForeground3,
            c.neutralBackground1,
            c.transparentStroke,
          ),
          // In dark mode Fluent's neutralBackground2 rather than its near-black
          // fourth step, so it sits as deep as the other tints.
          Fluent2BadgeColor.informative => (
            t.brightness == Brightness.dark
                ? c.neutralBackground2
                : c.neutralBackground4,
            c.neutralForeground3,
            c.neutralStroke2,
          ),
          Fluent2BadgeColor.severe => (
            s.paletteDarkOrangeBackground1,
            s.paletteDarkOrangeForeground1,
            s.paletteDarkOrangeBorder1,
          ),
          Fluent2BadgeColor.subtle => (
            c.neutralBackground1,
            c.neutralForeground3,
            c.neutralStroke2,
          ),
          Fluent2BadgeColor.success => (
            s.paletteGreenBackground1,
            s.paletteGreenForeground1,
            s.paletteGreenBorder1,
          ),
          Fluent2BadgeColor.warning => (
            s.paletteYellowBackground1,
            s.paletteYellowForeground1,
            s.paletteYellowBorder1,
          ),
        };
        return Fluent2BadgeColors(fill: fill, foreground: ink, stroke: stroke);
    }
  }

  /// The text colour of a badge without a background.
  static Color _pageInk(Fluent2ThemeData t, Fluent2BadgeColor color) {
    final c = t.colors;
    return switch (color) {
      Fluent2BadgeColor.brand =>
        t.isDark ? c.brandForeground2 : c.brandForeground1,
      Fluent2BadgeColor.danger => t.tone(Fluent2Tone.danger).foreground,
      Fluent2BadgeColor.important => c.neutralForeground1,
      Fluent2BadgeColor.informative => c.neutralForeground3,
      Fluent2BadgeColor.severe => t.tone(Fluent2Tone.severe).foreground,
      Fluent2BadgeColor.subtle =>
        t.isDark ? c.neutralForegroundStaticInverted : c.neutralForeground3,
      Fluent2BadgeColor.success => t.tone(Fluent2Tone.success).foreground,
      Fluent2BadgeColor.warning => t.tone(Fluent2Tone.warning).foreground,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('stroke', stroke));
  }
}

/// A short label for a status or a category. For a number, use [Fluent2Badge].
///
/// A dot or an icon alone needs a [semanticLabel] for screen readers.
///
/// ```dart
/// Fluent2LabelBadge(label: Text('Draft'), appearance: Fluent2BadgeAppearance.tint, color: Fluent2BadgeColor.informative)
/// ```
class Fluent2LabelBadge extends StatelessWidget {
  /// A badge with [label].
  const Fluent2LabelBadge({
    this.label,
    this.icon,
    this.iconPosition = Fluent2IconPosition.before,
    this.appearance = Fluent2BadgeAppearance.filled,
    this.color = Fluent2BadgeColor.brand,
    this.size = Fluent2BadgeSize.medium,
    this.shape = Fluent2BadgeShape.circular,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.badgeTheme].
  ///
  /// Doesn't use `tapTargetSize`.
  final Fluent2Style? style;

  /// The text. Not shown at the sizes that are dots.
  final Widget? label;

  /// An icon beside the text.
  final Widget? icon;

  /// Whether [icon] is before or after the text.
  final Fluent2IconPosition iconPosition;

  /// {@template fluent2.appearance}
  /// How strongly it stands out.
  /// {@endtemplate}
  final Fluent2BadgeAppearance appearance;

  /// The colour.
  final Fluent2BadgeColor color;

  /// The size.
  final Fluent2BadgeSize size;

  /// The corners.
  final Fluent2BadgeShape shape;

  /// The name for a screen reader; [label] when null.
  final String? semanticLabel;

  /// The corner radius of [shape] at [size] and [height] in [theme]; Fluent's
  /// own when that is null.
  static double radiusOf(
    Fluent2BadgeShape shape,
    Fluent2BadgeSize size,
    double height, [
    Fluent2ThemeData? theme,
  ]) {
    final c =
        (theme?.shapeScheme ?? Fluent2ThemeData.defaultShapeScheme).corners;
    return switch (shape) {
      Fluent2BadgeShape.circular => fluent2RoundEnd(c, height),
      Fluent2BadgeShape.rounded =>
        size.index <= Fluent2BadgeSize.small.index ? c.extraSmall : c.small,
      Fluent2BadgeShape.square => Fluent2Radius.none,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final own = Fluent2BadgeColors.of(t, appearance, color);
    final look = Fluent2StyleOf([style, t.badgeTheme], const {});
    final face = Fluent2BadgeColors(
      fill: look.backgroundColor ?? own.fill,
      foreground: look.foregroundColor ?? own.foreground,
      stroke: look.side?.color ?? look.sideColor ?? own.stroke,
    );
    final words = size.isDot ? null : label;
    final spoken = semanticLabel ?? fluent2PlainText(label);
    final type = size.index <= Fluent2BadgeSize.small.index
        ? t.caption2Strong
        : t.caption1Strong;
    final gap = size == Fluent2BadgeSize.extraLarge
        ? t.spacing.sNudge
        : t.spacing.xs;
    final glyph = icon == null
        ? null
        // The glyph grows with the reader's text, as the words beside it do.
        : fluent2IconSlot(
            icon!,
            size: MediaQuery.textScalerOf(context)
                .scale(look.iconSize ?? size.glyph),
            color: face.foreground,
          );
    Widget? content;
    if (words != null) {
      final text = fluent2CapCentred(
        fluent2Text(
          words,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: type.merge(look.textStyle).c(face.foreground),
        ),
      );
      content = glyph == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [
                if (iconPosition == Fluent2IconPosition.before) glyph,
                Flexible(child: text),
                if (iconPosition == Fluent2IconPosition.after) glyph,
              ],
            );
    } else if (glyph != null) {
      content = glyph;
    }
    // The words' own 2 at each side are in the padding; a glyph alone
    // reaches into them, as Fluent's negative margin does.
    final side = words == null
        ? (size.padding - t.spacing.xxs).clamp(0.0, double.infinity)
        : size.padding;
    // A rounded badge takes the badge theme's outline, else the shape
    // scale's small step, as a corner no more than half its height.
    final corner = shape == Fluent2BadgeShape.rounded
        ? fluent2CornerOf(
            look.shape ?? fluent2RadiusOutline(t, look.borderRadius),
            size.side,
            radiusOf(shape, size, size.side, t),
          ).clamp(0, size.side / 2).toDouble()
        : radiusOf(shape, size, size.side, t);
    // A style's corners, each held over the badge's own step.
    final held = look.partCorners(t, switch (shape) {
      Fluent2BadgeShape.circular => RawCorner.full,
      Fluent2BadgeShape.rounded =>
        size.index <= Fluent2BadgeSize.small.index
            ? RawCorner.extraSmall
            : RawCorner.small,
      Fluent2BadgeShape.square => RawCorner.none,
    });
    final badge = ConstrainedBox(
      constraints: fluent2Constraints(
        look,
        minWidth: size.side,
        minHeight: size.side,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: face.fill,
          borderRadius: held == null
              ? BorderRadius.circular(corner)
              : fluent2CornerRadii(t, held, size.side),
          border: Border.all(
            color: face.stroke,
            width: look.side?.width ?? 1.0,
          ),
        ),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(horizontal: side.toDouble()),
          child: Center(widthFactor: 1, heightFactor: 1, child: content),
        ),
      ),
    );
    return Semantics(
      label: spoken,
      excludeSemantics: spoken != null,
      child: size.isDot
          ? SizedBox(width: size.side, height: size.side, child: badge)
          : badge,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<Fluent2IconPosition>(
          'iconPosition',
          iconPosition,
          defaultValue: Fluent2IconPosition.before,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2BadgeAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeColor>(
          'color',
          color,
          defaultValue: Fluent2BadgeColor.brand,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeSize>(
          'size',
          size,
          defaultValue: Fluent2BadgeSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeShape>(
          'shape',
          shape,
          defaultValue: Fluent2BadgeShape.circular,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The colour of a [Fluent2Badge].
enum Fluent2BadgeCountColor {
  /// The brand colour, the default.
  brand,

  /// Red, for something urgent.
  danger,

  /// Black, or white in dark mode.
  important,

  /// Grey.
  informative,
}

/// A number on the corner of [child], such as an icon, or on its own. It isn't
/// shown for 0 unless [showZero] is set. [Fluent2Badge.dot] shows only a dot.
///
/// ```dart
/// Fluent2Badge(3, color: Fluent2BadgeCountColor.danger, semanticLabel: '3 unread messages', child: Icon(Fluent2Icons.mail))
/// ```
class Fluent2Badge extends StatelessWidget {
  /// A badge with [count].
  const Fluent2Badge(
    this.count, {
    this.style,
    super.key,
    this.semanticLabel,
    this.child,
    this.overflowCount = 99,
    this.showZero = false,
    this.color = Fluent2BadgeCountColor.brand,
    this.appearance = Fluent2BadgeAppearance.filled,
    this.size = Fluent2BadgeSize.medium,
    this.shape = Fluent2BadgeShape.circular,
  }) : assert(count >= 0, 'a count is never negative'),
       assert(overflowCount > 0, 'a positive overflow count'),
       _dot = false;

  /// A small dot that says only that there is something new.
  const Fluent2Badge.dot({
    this.style,
    super.key,
    this.semanticLabel,
    this.child,
    this.color = Fluent2BadgeCountColor.brand,
    this.appearance = Fluent2BadgeAppearance.filled,
    this.shape = Fluent2BadgeShape.circular,
  }) : count = 0,
       overflowCount = 99,
       showZero = false,
       size = Fluent2BadgeSize.tiny,
       _dot = true;

  /// The number.
  final int count;

  /// The largest number shown. Above it, this number and a plus: "99+".
  final int overflowCount;

  final bool _dot;

  /// Whether it is shown for 0.
  final bool showZero;

  /// The colour.
  final Fluent2BadgeCountColor color;

  /// Whether it is [Fluent2BadgeAppearance.filled] or
  /// [Fluent2BadgeAppearance.ghost].
  final Fluent2BadgeAppearance appearance;

  /// The size. A dot is always small.
  final Fluent2BadgeSize size;

  /// The corners.
  final Fluent2BadgeShape shape;

  /// The name for a screen reader, such as "3 unread messages"; when null the
  /// number, or "New" for a dot.
  final String? semanticLabel;

  /// What the badge is on; null shows the badge alone.
  final Widget? child;

  /// [count] as text, or "99+" when it is above an [overflow] of 99.
  static String textOf(int count, int overflow) =>
      count > overflow ? '$overflow+' : '$count';

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.badge].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final badgeColor = switch (color) {
      Fluent2BadgeCountColor.brand => Fluent2BadgeColor.brand,
      Fluent2BadgeCountColor.danger => Fluent2BadgeColor.danger,
      Fluent2BadgeCountColor.important => Fluent2BadgeColor.important,
      Fluent2BadgeCountColor.informative => Fluent2BadgeColor.informative,
    };
    final Widget? badge;
    if (_dot) {
      badge = Fluent2LabelBadge(
        appearance: appearance,
        color: badgeColor,
        size: Fluent2BadgeSize.tiny,
        shape: shape,
        semanticLabel:
            semanticLabel ?? Fluent2Localizations.of(context).newItem,
      );
    } else if (count == 0 && !showZero) {
      badge = null;
    } else {
      final digits = RawWidgetsLocalizations.of(context);
      final text = count > overflowCount
          ? '${digits.formatDecimal(overflowCount)}+'
          : digits.formatDecimal(count);
      badge = Fluent2LabelBadge(
        label: Text(text),
        appearance: appearance,
        color: badgeColor,
        size: size.isDot ? Fluent2BadgeSize.small : size,
        shape: shape,
        semanticLabel: semanticLabel ?? text,
      );
    }
    final under = child;
    if (under == null) return badge ?? const SizedBox.shrink();
    if (badge == null) return under;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        under,
        PositionedDirectional(
          top: _dot ? 0 : -Fluent2Spacing.xs,
          end: _dot ? 0 : -Fluent2Spacing.xs,
          child: badge,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('overflowCount', overflowCount, defaultValue: 99))
      ..add(FlagProperty('showZero', value: showZero, ifTrue: 'showZero'))
      ..add(
        EnumProperty<Fluent2BadgeCountColor>(
          'color',
          color,
          defaultValue: Fluent2BadgeCountColor.brand,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2BadgeAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeSize>(
          'size',
          size,
          defaultValue: Fluent2BadgeSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2BadgeShape>(
          'shape',
          shape,
          defaultValue: Fluent2BadgeShape.circular,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The state of a task in a [Fluent2StatusGlyph].
enum Fluent2TaskStatus {
  /// Not started: an empty grey circle.
  notStarted,

  /// In progress: a clock in the brand colour.
  inProgress,

  /// Done: a green check mark.
  done,

  /// At risk: an amber warning triangle.
  atRisk,

  /// Blocked: a red error circle.
  blocked,

  /// Cancelled: a grey circle with a cross.
  cancelled,
}

/// The size of a [Fluent2StatusGlyph]. It grows with the system's text size.
enum Fluent2StatusGlyphSize {
  /// 16, for a dense row.
  small(16),

  /// 20, the default.
  medium(20);

  /// A size of [side].
  const Fluent2StatusGlyphSize(this.side);

  /// The width and height at normal text size.
  final double side;
}

/// An icon for the state of a task, with an optional label. Don't use the icon
/// alone where its meaning matters; add a [label] or a column heading.
///
/// [Fluent2StatusGlyph.work] is for work that runs by itself, such as an
/// upload.
///
/// ```dart
/// Fluent2StatusGlyph(Fluent2TaskStatus.done, label: 'Done')
/// ```
class Fluent2StatusGlyph extends StatelessWidget {
  /// An icon for [status].
  const Fluent2StatusGlyph(
    this.status, {
    this.label,
    this.size = Fluent2StatusGlyphSize.medium,
    this.semanticLabel,
    this.style,
    super.key,
  }) : work = null;

  /// An icon for work that runs by itself, in the state [work]. It turns while
  /// the work runs and changes smoothly to the next state.
  ///
  /// ```dart
  /// const Fluent2StatusGlyph.work(RawWorkState.working, label: 'Uploading')
  /// ```
  const Fluent2StatusGlyph.work(
    RawWorkState this.work, {
    this.label,
    this.size = Fluent2StatusGlyphSize.medium,
    this.semanticLabel,
    this.style,
    super.key,
  }) : status = work == RawWorkState.done
           ? Fluent2TaskStatus.done
           : work == RawWorkState.failed
           ? Fluent2TaskStatus.blocked
           : work == RawWorkState.needsYou
           ? Fluent2TaskStatus.atRisk
           : work == RawWorkState.working
           ? Fluent2TaskStatus.inProgress
           : Fluent2TaskStatus.notStarted;

  /// The state of the task. For [Fluent2StatusGlyph.work], the closest one to
  /// its state.
  final Fluent2TaskStatus status;

  /// The state of the work; null when it shows [status].
  final RawWorkState? work;

  /// The label after the icon; null shows the icon alone.
  final String? label;

  /// The size.
  final Fluent2StatusGlyphSize size;

  /// The name for a screen reader; when null [label], or else the state.
  final String? semanticLabel;

  /// The icon and its colour for [status].
  static (IconData, Color) glyphOf(
    Fluent2ThemeData t,
    Fluent2TaskStatus status,
  ) => switch (status) {
    Fluent2TaskStatus.notStarted => (
      Fluent2Icons.circle,
      t.colors.neutralForeground3,
    ),
    Fluent2TaskStatus.inProgress => (
      Fluent2Icons.clock,
      t.colors.brandForeground1,
    ),
    Fluent2TaskStatus.done => (
      Fluent2Icons.checkmarkCircleFilled,
      t.tone(Fluent2Tone.success).foreground,
    ),
    Fluent2TaskStatus.atRisk => (
      Fluent2Icons.warningFilled,
      t.tone(Fluent2Tone.warning).foreground,
    ),
    Fluent2TaskStatus.blocked => (
      Fluent2Icons.errorCircleFilled,
      t.tone(Fluent2Tone.danger).foreground,
    ),
    Fluent2TaskStatus.cancelled => (
      Fluent2Icons.dismissCircle,
      t.colors.neutralForeground3,
    ),
  };

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.badge].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    // It grows with the words beside it.
    final side = MediaQuery.textScalerOf(context).scale(size.side);
    final Widget mark;
    if (work case final work?) {
      mark = RawWorkMark(
        state: work,
        semanticLabel: '',
        motion:
            style?.motion ??
            t.components.badge.motion ??
            fluent2Timed(t.motion.normal, t.motion.easyEase),
        turnTime: const Duration(milliseconds: 1500),
        builder: (context, details) => AnimatedBuilder(
          animation: details.repaint,
          builder: (context, _) => Stack(
            alignment: Alignment.center,
            children: [
              for (final state in RawWorkState.values)
                if (details.shareOf(state) case final share when share > 0)
                  Opacity(
                    opacity: share.clamp(0.0, 1.0),
                    child: _WorkGlyph(
                      state,
                      side: side,
                      turn: details.turn,
                      mirrored: details.questionMark != '?',
                    ),
                  ),
            ],
          ),
        ),
      );
    } else {
      final (glyph, ink) = glyphOf(t, status);
      mark = Icon(glyph, size: side, color: ink);
    }
    final words = label;
    return Semantics(
      label:
          semanticLabel ??
          words ??
          switch (work) {
            null => _statusWord(Fluent2Localizations.of(context), status),
            final work => RawWidgetsLocalizations.of(
              context,
            ).workStateLabel(work),
          },
      excludeSemantics: true,
      child: words == null
          ? mark
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: size == Fluent2StatusGlyphSize.small
                  ? t.spacing.xs
                  : t.spacing.sNudge,
              children: [
                mark,
                Flexible(
                  child: Text(
                    words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (size == Fluent2StatusGlyphSize.small
                                ? t.caption1
                                : t.body1)
                            .c(t.textPrimary),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<Fluent2TaskStatus>('status', status))
      ..add(EnumProperty<RawWorkState>('work', work, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        EnumProperty<Fluent2StatusGlyphSize>(
          'size',
          size,
          defaultValue: Fluent2StatusGlyphSize.medium,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// One state of [Fluent2StatusGlyph.work].
class _WorkGlyph extends StatelessWidget {
  const _WorkGlyph(
    this.state, {
    required this.side,
    required this.turn,
    required this.mirrored,
  });

  final RawWorkState state;
  final double side;
  final double turn;

  // The question mark as Arabic writes it.
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    Icon glyph(IconData data, Color ink) => Icon(data, size: side, color: ink);
    final quiet = t.colors.neutralForeground3;
    return switch (state) {
      RawWorkState.waiting => glyph(Fluent2Icons.circle, quiet),
      RawWorkState.working => SizedBox.square(
        dimension: side,
        child: Padding(
          padding: EdgeInsets.all(side / 10),
          child: CustomPaint(
            painter: Fluent2RingPainter(
              phase: (turn + 0.25) % 1,
              track: t.colors.brandStroke2Contrast,
              arc: t.colors.brandStroke1,
              stroke: side / 10,
            ),
          ),
        ),
      ),
      RawWorkState.paused => Stack(
        alignment: Alignment.center,
        children: [
          glyph(Fluent2Icons.circle, quiet),
          Icon(Fluent2Icons.pauseFilled, size: side / 2, color: quiet),
        ],
      ),
      RawWorkState.needsYou => Transform.flip(
        flipX: mirrored,
        child: glyph(
          Fluent2Icons.questionCircleFilled,
          t.colors.brandForeground1,
        ),
      ),
      RawWorkState.done => glyph(
        Fluent2Icons.checkmarkCircleFilled,
        t.tone(Fluent2Tone.success).foreground,
      ),
      RawWorkState.failed => glyph(
        Fluent2Icons.dismissCircleFilled,
        t.tone(Fluent2Tone.danger).foreground,
      ),
    };
  }
}

// A status's words, in the app's language.
String _statusWord(Fluent2Localizations words, Fluent2TaskStatus status) =>
    switch (status) {
      Fluent2TaskStatus.notStarted => words.taskNotStarted,
      Fluent2TaskStatus.inProgress => words.taskInProgress,
      Fluent2TaskStatus.done => words.taskDone,
      Fluent2TaskStatus.atRisk => words.taskAtRisk,
      Fluent2TaskStatus.blocked => words.taskBlocked,
      Fluent2TaskStatus.cancelled => words.taskCancelled,
    };
