// The comic page: square inked panels, narration captions, and the tiers they stand in. Nothing here has a lip shadow; a
// panel is a 3 px contour on a flat fill, and the white between panels is the gutter.
import 'package:ui_core/ui_core.dart' show RawCorner;
import 'package:ui_core/ui_core.dart' show RawWindowSizeClass;
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'layout.dart';
import 'theme.dart';
import 'parts/reach.dart' show ComicRingInClip;
import 'press.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';

/// Who a caption or a tag speaks for, which gives it its colour.
enum ComicSpeaker {
  /// The story itself: the colour of captions, [ComicColors.caption].
  narrator,

  /// A fact: a dark label with light text.
  fact,

  /// The current user: the accent colour, [ComicColors.primary].
  currentUser,

  /// The group: the second colour, [ComicColors.shade].
  group,

  /// Nobody: plain paper.
  plain,
}

/// The background and the text colour of [tone].
(Color, Color) comicToneColors(ComicSpeaker tone, ComicColors c) =>
    switch (tone) {
      ComicSpeaker.narrator => (c.caption, c.onCaption),
      ComicSpeaker.fact => (c.outline, c.paper),
      ComicSpeaker.currentUser => (c.primary, c.onPrimary),
      ComicSpeaker.group => (c.shade, c.onShade),
      ComicSpeaker.plain => (c.paper, c.onPaper),
    };

/// A small box with a text that tells the story, such as "Meanwhile…".
///
/// It fits into the corner of a panel. With [free] it has an outline on all
/// sides, for a place on a picture.
///
/// ```dart
/// ComicCaption(Text('Meanwhile, by the lake'), icon: Icon(ComicGlyphs.mapPin))
/// ```
class ComicCaption extends StatelessWidget {
  /// A caption with [words].
  const ComicCaption(
    this.words, {
    super.key,
    this.style,
    this.icon,
    this.tone = ComicSpeaker.narrator,
    this.free = false,
    this.tight = false,
    this.textStart,
  });

  /// The distance from the start of the caption to its text, to align it with
  /// something; that of its padding when null.
  final double? textStart;

  /// Its style, over [ComicComponentThemes.captionStyle], then
  /// [ComicComponentThemes.badgeStyle].
  ///
  /// Also uses `iconColor` and `iconSize`.
  final ComicStyle? style;

  /// The text.
  final Widget words;

  /// An icon before the text.
  final Widget? icon;

  /// Its colour.
  final ComicSpeaker tone;

  /// Whether it has an outline on all sides.
  final bool free;

  /// Whether it is smaller, for a small panel.
  final bool tight;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final (fill, letters) = comicToneColors(tone, t.colors);
    final look = comicStyleOf([
      style,
      t.components.captionStyle,
      t.components.badgeStyle,
    ], const {});
    final line = comicBorderSide(t, look, t.colors.darkModeLine);
    final size = tight ? 11.0 : 12.0;
    return comicSized(
      look,
      Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) => DecoratedBox(
            decoration: shape != null
                ? ShapeDecoration(
                    color: look.backgroundColor ?? fill,
                    shape: shape.copyWith(side: line),
                  )
                : BoxDecoration(
                    color: look.backgroundColor ?? fill,
                    border: free
                        ? Border.fromBorderSide(line)
                        : BorderDirectional(end: line, bottom: line),
                  ),
            child: Padding(
              padding:
                  (look.padding(Directionality.of(context)) ??
                          t.density.padding(
                            (tight
                                    ? const EdgeInsetsDirectional.fromSTEB(
                                        7,
                                        4,
                                        7,
                                        3,
                                      )
                                    : free
                                    ? const EdgeInsetsDirectional.fromSTEB(
                                        10,
                                        6,
                                        10,
                                        5,
                                      )
                                    : const EdgeInsetsDirectional.fromSTEB(
                                        10,
                                        5,
                                        10,
                                        4,
                                      ))
                                .resolve(Directionality.of(context)),
                          ))
                      .add(shape?.dimensions ?? EdgeInsets.zero)
                      .add(
                        shape == null
                            ? EdgeInsets.zero
                            : const EdgeInsets.all(ComicSpace.close),
                      )
                      .resolve(Directionality.of(context))
                      .startAt(textStart, Directionality.of(context)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    ComicGlyphBox(
                      icon!,
                      size: look.iconSize ?? 15,
                      color: look.iconColor ?? look.foregroundColor ?? letters,
                    ),
                    const SizedBox(width: ComicSpace.close),
                  ],
                  Flexible(
                    child: comicText(
                      words,
                      look.textStyle ??
                          t.type.text(
                            size,
                            free ? 1.3 : 1.2,
                            weight: FontWeight.w800,
                            color: look.foregroundColor ?? letters,
                            tracking: free ? .05 : .06,
                          ),
                      capitals: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('words', words))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<ComicSpeaker>(
          'tone',
          tone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(
        FlagProperty('free', value: free, ifTrue: 'free', defaultValue: false),
      )
      ..add(
        FlagProperty(
          'tight',
          value: tight,
          ifTrue: 'tight',
          defaultValue: false,
        ),
      );
  }
}

/// The backgrounds of a [ComicPanel].
enum ComicPanelFill {
  /// The normal background, [ComicColors.card].
  plain,

  /// A quieter background, [ComicColors.inset].
  inset,

  /// The light tint of the second colour.
  dots,

  /// The light tint of the accent colour, for the current user.
  currentUserDots,

  /// The yellow of captions.
  lamp,
}

/// Gives the panels of a slanted [ComicTier] their slanted side.
class _SlantScope extends InheritedWidget {
  const _SlantScope({
    required this.slant,
    required this.lastPanel,
    required super.child,
  });
  final double slant;
  final bool lastPanel;
  @override
  bool updateShouldNotify(_SlantScope old) =>
      old.slant != slant || old.lastPanel != lastPanel;
}

/// The space that a slanted side takes from a panel, at its start and at its
/// end.
(double, double) comicSlantInset(BuildContext context) {
  final s = context.dependOnInheritedWidgetOfExactType<_SlantScope>();
  if (s == null) return (0, 0);
  return s.lastPanel ? (s.slant, 0) : (0, s.slant);
}

class _SlantClip extends CustomClipper<Path> {
  _SlantClip(this.slant, this.lastPanel, this.rtl);
  final double slant;
  final bool lastPanel, rtl;
  @override
  Path getClip(Size s) {
    final p = Path();
    double x(double v) => rtl ? s.width - v : v;
    if (lastPanel) {
      p
        ..moveTo(x(slant), 0)
        ..lineTo(x(s.width), 0)
        ..lineTo(x(s.width), s.height)
        ..lineTo(x(0), s.height);
    } else {
      p
        ..moveTo(x(0), 0)
        ..lineTo(x(s.width), 0)
        ..lineTo(x(s.width - slant), s.height)
        ..lineTo(x(0), s.height);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_SlantClip o) =>
      o.slant != slant || o.lastPanel != lastPanel || o.rtl != rtl;
}

extension _StartAt on EdgeInsets {
  /// The same space with [start] at the start side.
  EdgeInsets startAt(double? start, TextDirection direction) => start == null
      ? this
      : direction == TextDirection.ltr
      ? copyWith(left: start)
      : copyWith(right: start);
}

/// The space at the start side.
double _startOf(EdgeInsetsGeometry insets, BuildContext context) {
  final direction = Directionality.of(context);
  final resolved = insets.resolve(direction);
  return direction == TextDirection.ltr ? resolved.left : resolved.right;
}

/// The usual space inside a panel.
EdgeInsets comicPanelInset(ComicThemeData t) => t.desk
    ? const EdgeInsets.fromLTRB(
        ComicSpace.room,
        ComicSpace.wide,
        ComicSpace.room,
        ComicSpace.room,
      )
    : const EdgeInsets.all(ComicSpace.gap);

/// The box that everything on a page is in: an outline, a background, and an
/// optional [caption] in its corner.
///
/// ```dart
/// ComicPanel(caption: Text('Coming up'), captionIcon: Icon(ComicGlyphs.calendar), child: ComicListTile(isFirst: true, title: Text('Fri 4 Dec')))
/// ```
class ComicPanel extends StatelessWidget {
  /// A panel with [child].
  const ComicPanel({
    super.key,
    this.style,
    this.child,
    this.caption,
    this.captionIcon,
    this.captionTone = ComicSpeaker.narrator,
    this.fill = ComicPanelFill.plain,
    this.bleed = false,
    this.padding,
    this.compact = false,
    this.shrinkWrap = false,
    this.onPressed,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.panelStyle], then
  /// [ComicComponentThemes.cardStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  /// The content.
  final Widget? child;

  /// A caption in the corner; null for none.
  final Widget? caption;

  /// An icon in the caption.
  final Widget? captionIcon;

  /// The colour of the caption.
  final ComicSpeaker captionTone;

  /// The background.
  final ComicPanelFill fill;

  /// Whether [child] fills the panel up to its outline, such as a picture.
  final bool bleed;

  /// Whether a picture chart inside has its short form on a phone.
  final bool compact;

  /// Whether it is only as large as [child], for a panel without a caption.
  final bool shrinkWrap;

  /// The space inside; when null, [comicPanelInset].
  final EdgeInsetsGeometry? padding;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// The name for a screen reader, when the panel can be pressed.
  final String? semanticLabel;

  /// Whether it is selected; null when it can't be.
  final bool? selected;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context),
        look = comicStyleOf([
          style,
          ComicTheme.of(context).components.panelStyle,
          ComicTheme.of(context).components.cardStyle,
        ], const {});
    if (onPressed == null) {
      final face = _build(context, {
        if (selected == true) WidgetState.selected,
      });
      return selected == null
          ? face
          : Semantics(
              container: true,
              selected: selected,
              label: semanticLabel,
              child: face,
            );
    }
    return comicSized(
      look,
      ComicPressable(
        look: look,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: semanticLabel ?? comicTextOf(caption),
        selected: selected,
        outline: comicPartShapes(t, look, RawCorner.medium),
        overlay: look.overlayColor,
        builder: _build,
      ),
    );
  }

  Widget _build(BuildContext context, Set<WidgetState> states) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([
          style,
          t.components.panelStyle,
          t.components.cardStyle,
        ], states),
        rim = comicBorderSide(
          t,
          comicStyleOf([
            style,
            t.components.panelStyle,
            t.components.cardStyle,
          ], states),
          c.darkModeLine,
          3,
        );
    final (slantStart, slantEnd) = comicSlantInset(context);
    final inset =
        look.padding(Directionality.of(context)) ??
        padding ??
        comicPanelInset(t);
    // The caption stands a margin in from the rim, boxed on all four sides, with room enough inside it for its words to
    // start on the keyline of the panel's own words.
    final insetStart = _startOf(inset, context);
    final captionMargin =
        bleed || insetStart >= ComicSpace.close + ComicSpace.near
        ? ComicSpace.close
        : ComicSpace.tight;
    final Widget? body = child == null
        ? null
        : bleed
        ? child
        // The panel's words keep to its inset; the caption is the frame's corner tag, outside it.
        : Padding(
            padding: inset.add(
              EdgeInsetsDirectional.only(start: slantStart, end: slantEnd),
            ),
            child: child,
          );
    Widget inner = shrinkWrap && caption == null
        ? body ?? const SizedBox.shrink()
        : ComicColumn(
            children: [
              if (caption != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: slantStart + captionMargin,
                    top: captionMargin,
                    end: slantEnd + captionMargin,
                  ),
                  child: ComicCaption(
                    caption!,
                    icon: captionIcon,
                    tone: captionTone,
                    free: true,
                    tight: slantStart + slantEnd > 0,
                    // The caption's words on the keyline of the panel's own words.
                    textStart: bleed ? null : insetStart - captionMargin,
                  ),
                ),
              if (body != null) ComicGrow(child: body),
            ],
          );
    if (compact) inner = ComicCompactScope(on: true, child: inner);
    inner = switch (fill) {
      ComicPanelFill.dots ||
      ComicPanelFill.currentUserDots => ComicDotsScope(child: inner),
      ComicPanelFill.lamp => ComicLetteringScope(c.onCaption, child: inner),
      _ => inner,
    };
    final panelColor =
        look.backgroundColor ??
        switch (fill) {
          ComicPanelFill.inset => c.inset,
          ComicPanelFill.dots => c.shadeTint,
          ComicPanelFill.currentUserDots => c.currentUserBackground,
          ComicPanelFill.lamp => c.caption,
          _ => c.card,
        };
    final slant = context.dependOnInheritedWidgetOfExactType<_SlantScope>();
    if (look.foregroundColor != null) {
      inner = ComicLetteringScope(look.foregroundColor!, child: inner);
    }
    if (look.textStyle != null) {
      inner = DefaultTextStyle.merge(style: look.textStyle!, child: inner);
    }
    final content = inner;
    return AnimatedComicShape(
      shape: slant == null
          ? comicPartShape(t, look, RawCorner.medium)
          : look.shape,
      builder: (context, shape) {
        Widget box;
        if (shape != null) {
          final outline = shape.copyWith(side: rim);
          box = ComicStateDecoration(
            decoration: ShapeDecoration(color: panelColor, shape: outline),
            child: Padding(
              padding: EdgeInsets.all(rim.width),
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: comicInsetShape(shape, rim.width),
                  textDirection: Directionality.of(context),
                ),
                child: ComicRingInClip(
                  child: Padding(
                    padding: shape.copyWith(side: BorderSide.none).dimensions,
                    child: content,
                  ),
                ),
              ),
            ),
          );
        } else if (slant != null) {
          final clip = _SlantClip(
            slant.slant,
            slant.lastPanel,
            Directionality.of(context) == TextDirection.rtl,
          );
          box = ClipPath(
            clipper: clip,
            child: ColoredBox(
              color: rim.color,
              child: Padding(
                padding: EdgeInsets.all(rim.width),
                child: ClipPath(
                  clipper: clip,
                  child: ColoredBox(
                    color: panelColor,
                    child: ComicRingInClip(child: inner),
                  ),
                ),
              ),
            ),
          );
        } else {
          box = ComicStateDecoration(
            decoration: BoxDecoration(
              color: panelColor,
              border: Border.fromBorderSide(rim),
            ),
            child: Padding(
              padding: EdgeInsets.all(rim.width),
              child: ClipRect(child: ComicRingInClip(child: inner)),
            ),
          );
        }
        return box;
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'captionIcon',
          captionIcon,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ComicSpeaker>(
          'captionTone',
          captionTone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(
        EnumProperty<ComicPanelFill>(
          'fill',
          fill,
          defaultValue: ComicPanelFill.plain,
        ),
      )
      ..add(
        FlagProperty(
          'bleed',
          value: bleed,
          ifTrue: 'bleed',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'compact',
          value: compact,
          ifTrue: 'compact',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifTrue: 'shrinkWrap',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// How a [ComicTier] arranges its panels on a phone.
enum ComicTierLayout {
  /// Two beside each other.
  pairs,

  /// Two beside each other, then one, and so on.
  strip,

  /// Below each other.
  stack,
}

/// A row of panels of the same height, for the pages of an app that looks like
/// a comic. On a phone it wraps as [phone] says.
///
/// Without [spans] the panels are equally wide; of five, the last is wider.
///
/// ```dart
/// ComicTier(spans: const [5, 3], phone: ComicTierLayout.pairs, children: [ComicPanel(child: a), ComicPanel(child: b)])
/// ```
class ComicTier extends StatelessWidget {
  /// Creates a [ComicTier].
  const ComicTier({
    super.key,
    required this.children,
    this.spans,
    this.phone = ComicTierLayout.pairs,
    this.slanted = false,
  });

  /// The panels, usually [ComicPanel]s.
  final List<Widget> children;

  /// The share of the width for each panel. A phone doesn't use them.
  final List<int>? spans;

  /// How the panels are arranged on a phone.
  final ComicTierLayout phone;

  /// Whether the gap between two panels is slanted. Use it at most once on a
  /// page.
  final bool slanted;

  static const double _least = 130;

  static List<int> _shares(int n) => switch (n) {
    1 => const [1],
    2 => const [1, 1],
    3 => const [1, 1, 1],
    4 => const [1, 1, 1, 1],
    5 => const [1, 1, 1, 1, 2],
    _ => List.filled(n, 1),
  };

  Widget _row(List<Widget> cells, List<int> flex, double gap, double slant) {
    final sum = flex.fold<int>(0, (a, b) => a + b);
    return ComicEqualRow(
      flex: flex,
      gap: gap,
      columns: sum,
      pull: slant,
      children: slant > 0 && cells.length == 2
          ? [
              _SlantScope(slant: slant, lastPanel: false, child: cells[0]),
              _SlantScope(slant: slant, lastPanel: true, child: cells[1]),
            ]
          : cells,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final flex = spans ?? _shares(children.length);
    // A tablet lays a tier across as a desk does (a stretched phone column wastes its width), in the same gutter.
    final across = t.window != RawWindowSizeClass.compact;
    final gap = across ? 16.0 : 10.0;
    final slant = slanted && children.length == 2
        ? (t.desk ? 44.0 : 18.0)
        : 0.0;
    // Large text needs wider columns before its words break mid-word.
    final least = MediaQuery.textScalerOf(context).scale(_least);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.widthOf(context);
        final sum = flex.fold<int>(0, (a, b) => a + b);
        final smallest = flex.reduce(math.min);
        final fits = (w + gap) * smallest / sum - gap >= least;
        if (across && fits) {
          if (children.length <= 5 || spans != null) {
            return _row(children, flex, gap, slant);
          }
          // More than five stay a page of tiers of three.
          return ComicColumn(
            gap: gap,
            children: [
              for (var i = 0; i < children.length; i += 3)
                _row(
                  children.sublist(i, math.min(i + 3, children.length)),
                  List.filled(math.min(3, children.length - i), 1),
                  gap,
                  0,
                ),
            ],
          );
        }
        final halves = (w - gap) / 2 >= least;
        if (phone == ComicTierLayout.stack || !halves || children.length == 1) {
          return ComicColumn(gap: gap, children: children);
        }
        final rows = <Widget>[];
        var i = 0, turn = 0;
        while (i < children.length) {
          final single =
              i == children.length - 1 ||
              (phone == ComicTierLayout.strip && turn % 2 == 1);
          if (single) {
            rows.add(children[i]);
            i += 1;
          } else {
            rows.add(
              _row([children[i], children[i + 1]], const [1, 1], gap, slant),
            );
            i += 2;
          }
          turn += 1;
        }
        return ComicColumn(gap: gap, children: rows);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('spans', spans, defaultValue: null))
      ..add(
        EnumProperty<ComicTierLayout>(
          'phone',
          phone,
          defaultValue: ComicTierLayout.pairs,
        ),
      )
      ..add(
        FlagProperty(
          'slanted',
          value: slanted,
          ifTrue: 'slanted',
          defaultValue: false,
        ),
      );
  }
}

/// Panels below each other in one place of a [ComicTier].
///
/// ```dart
/// ComicPanelStack(children: [ComicPanel(child: a), ComicPanel(child: b)])
/// ```
class ComicPanelStack extends StatelessWidget {
  /// Creates a [ComicPanelStack].
  const ComicPanelStack({super.key, required this.children, this.grow = true});

  /// The panels.
  final List<Widget> children;

  /// Whether the last panel takes the height left over, so that the stack is as
  /// high as the panel beside it.
  final bool grow;
  @override
  Widget build(BuildContext context) => ComicColumn(
    gap: ComicTheme.of(context).desk ? 16 : 10,
    children: [
      for (var i = 0; i < children.length; i++)
        grow && i == children.length - 1
            ? ComicGrow(child: children[i])
            : children[i],
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty(
        'grow',
        value: grow,
        ifFalse: 'grow: false',
        defaultValue: true,
      ),
    );
  }
}

/// A smaller box inside a panel, such as for one of three numbers.
///
/// ```dart
/// ComicWell(child: Text('30 min'))
/// ```
class ComicWell extends StatelessWidget {
  /// A box for [child].
  const ComicWell({
    super.key,
    this.style,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      ComicSpace.close,
      ComicSpace.close,
      ComicSpace.close,
      ComicSpace.close,
    ),
    this.lamp = false,
  });

  /// Its style, over [ComicComponentThemes.cardStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ComicStyle? style;

  /// The content.
  final Widget child;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// Whether it has the yellow of captions, for the most important one.
  final bool lamp;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.cardStyle], const {});
    final rim = comicBorderSide(t, look, c.darkModeLine);
    Widget inside = lamp
        ? ComicLetteringScope(c.onCaption, child: child)
        : child;
    if (look.foregroundColor != null) {
      inside = ComicLetteringScope(look.foregroundColor!, child: inside);
    }
    if (look.textStyle != null) {
      inside = DefaultTextStyle.merge(style: look.textStyle, child: inside);
    }
    return AnimatedComicShape(
      shape: comicPartShape(t, look, RawCorner.medium),
      builder: (context, shape) => DecoratedBox(
        decoration: ShapeDecoration(
          color: look.backgroundColor ?? (lamp ? c.caption : c.inset),
          shape: (shape ?? const RoundedRectangleBorder()).copyWith(side: rim),
        ),
        child: Padding(
          padding:
              (look.padding(Directionality.of(context)) ??
                  t.density.padding(
                    padding.resolve(Directionality.of(context)),
                  )) +
              EdgeInsets.all(
                rim.width + comicCornerInset(shape, Directionality.of(context)),
              ) +
              (shape?.dimensions.resolve(Directionality.of(context)) ??
                  EdgeInsets.zero),
          child: inside,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.fromLTRB(
            ComicSpace.close,
            ComicSpace.close,
            ComicSpace.close,
            ComicSpace.close,
          ),
        ),
      )
      ..add(
        FlagProperty('lamp', value: lamp, ifTrue: 'lamp', defaultValue: false),
      );
  }
}

/// Tells the charts inside a [ComicPanel.compact] panel to use their short
/// form.
///
/// ```dart
/// ComicCompactScope(on: true, child: ComicBurst(number: '12'))
/// ```
class ComicCompactScope extends InheritedWidget {
  /// Creates a [ComicCompactScope].
  const ComicCompactScope({super.key, required this.on, required super.child});

  /// Whether the short form is used.
  final bool on;
  @override
  bool updateShouldNotify(ComicCompactScope old) => old.on != on;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('on', value: on, ifTrue: 'on', ifFalse: 'on: false'),
    );
  }
}

/// Whether [context] is in a compact panel on a phone.
bool comicCompactHere(BuildContext context) =>
    !ComicTheme.of(context).desk &&
    (context.dependOnInheritedWidgetOfExactType<ComicCompactScope>()?.on ??
        false);
