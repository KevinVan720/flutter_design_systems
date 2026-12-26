/// Images over the whole screen, one at a time, between two bars.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: GlossThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class GlossThumbnail extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// The small picture of `images[index]`.
  const GlossThumbnail({
    super.key,
    required this.images,
    required this.index,
    this.child,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The images the viewer turns through.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// Your own small picture, in place of the image's.
  final Widget? child;

  /// What a press does; null: it opens the viewer.
  final VoidCallback? onPressed;

  /// What a screen reader says; null: the image's title.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its look, over [GlossThemeData.mediaStyle].
  ///
  /// Reads only `fill` (the frame round the picture), `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf([style, theme.mediaStyle], const {});
    final direction = Directionality.of(context);
    final given = glossCornersOf(theme, so, RawCorner.medium, direction);
    final radius = glossCorner(theme, RawCorner.medium);
    final inner = glossCornersInset(
      given ?? BorderRadius.circular(radius),
      GlossMetrics.frameBorderWidth,
    )!;
    var frame = GlossSurfaceDecoration.well(c, radius: radius);
    if (so.backgroundColor case final fill?) frame = frame.glazed(fill);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: inner,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showGlossImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) {
        final focused = states.contains(WidgetState.focused);
        return AnimatedGlossSurface(
          decoration: frame.copyWith(
            edge: so.sideColor ?? (focused ? c.focus : null),
            side: so.side,
            shape: glossMould(so, theme),
            depth: so.depth,
            shadows: so.shadows,
            corners: given,
            glow: focused ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(GlossMetrics.frameBorderWidth),
            child: ClipRRect(
              clipper: GlossCornerClipper(inner, direction),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child ?? picture,
                  _Sheen(states: states),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawViewerImage>('images', images))
      ..add(IntProperty('index', index))
      ..add(DiagnosticsProperty<Widget>('child', child, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// The glaze over a small picture: a faint sheen across its top, brighter under
// the pointer, and a shade while it is pressed.
class _Sheen extends StatelessWidget {
  const _Sheen({required this.states});

  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final pressed = states.contains(WidgetState.pressed);
    final light = pressed
        ? 0.0
        : states.contains(WidgetState.hovered)
        ? 0.42
        : 0.15;
    return AnimatedContainer(
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: Color.fromRGBO(0, 0, 0, pressed ? 0.16 : 0),
        gradient: pressed
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Color.fromRGBO(255, 255, 255, light),
                  const Color(0x00FFFFFF),
                ],
              ),
      ),
    );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The images stand on the page's own porcelain between two bars, the lower one
/// with the title, the caption and the place. It opens out of the image's
/// [GlossThumbnail], where one is on the page, and closes into that of the image
/// shown last. [actionsBuilder] adds beads to the bar (share, delete) for the
/// image shown.
///
/// ```dart
/// showGlossImageViewer(context, images: photos, actionsBuilder: (context, index) => [GlossIconButton.plain(icon: const Icon(LucideIcons.share), tooltip: 'Share', onPressed: () {})])
/// ```
Future<int?> showGlossImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = GlossTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    GlossTheme(
      data: theme,
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: theme.colors.text),
        child: child,
      ),
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(const GlossSpinner(size: 40)),
      errorBuilder: (context, retry) => dressed(_Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => dressed(
        _Layout(
          details: details,
          pictures: pictures,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// From this width on there is room for beads beside a picture.
const double _wideFrom = 700;

const double _headHeight = 56;

// The foot's height: its words grow with the reader's text.
double _footHeight(BuildContext context, GlossThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * GlossSpacing.medium +
      GlossMetrics.lineGap;
}

EdgeInsets _paddingOf(BuildContext context, Size size, GlossThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 80.0 : 0.0;
  final clear = wide ? GlossSpacing.regular : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _headHeight + clear,
    math.max(side, edge.right),
    edge.bottom + _footHeight(context, theme) + clear,
  );
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf([theme.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    // Both bars go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: child,
        ),
      ),
    );
    Widget turn(String label, IconData icon, VoidCallback? go) => Center(
      child: shown(
        GlossIconButton(
          icon: GlossRoleIcon(icon, role: GlossRoleIcon.roles[icon]),
          tooltip: label,
          onPressed: go,
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: so.backgroundColor ?? c.page),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            GlossBar(
              child: Padding(
                padding: EdgeInsets.only(
                  top: edge.top,
                  left: edge.left + GlossSpacing.small,
                  right: edge.right + GlossSpacing.small,
                ),
                child: SizedBox(
                  height: _headHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: GlossSpacing.tight,
                    children: [
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        GlossIconButton.plain(
                          icon: const GlossRoleIcon(LucideIcons.minus),
                          tooltip: words.zoomOutTooltip,
                          onPressed: details.zoomOut,
                        ),
                        GlossIconButton.plain(
                          icon: const GlossRoleIcon(LucideIcons.plus),
                          tooltip: words.zoomInTooltip,
                          onPressed: details.zoomIn,
                        ),
                      ],
                      GlossIconButton(
                        icon: const GlossRoleIcon(LucideIcons.x),
                        tooltip: words.closeButtonLabel,
                        onPressed: details.close,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: GlossSpacing.regular,
            top: 0,
            bottom: 0,
            child: turn(
              words.previousImageTooltip,
              LucideIcons.chevronLeft,
              details.previous,
            ),
          ),
          PositionedDirectional(
            end: GlossSpacing.regular,
            top: 0,
            bottom: 0,
            child: turn(
              words.nextImageTooltip,
              LucideIcons.chevronRight,
              details.next,
            ),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: shown(
            GlossBar(
              edge: AxisDirection.up,
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  bottom: edge.bottom,
                ),
                child: _Plate(details: details, so: so),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// What the lower bar says of the image shown: its title and caption, and its
// place at the end.
class _Plate extends StatelessWidget {
  const _Plate({required this.details, required this.so});

  final RawImageViewerDetails details;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    Widget said(String text, TextStyle style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: GlossSpacing.pageMeasure),
        height: _footHeight(context, theme),
        padding: const EdgeInsets.symmetric(
          horizontal: GlossSpacing.regular,
          vertical: GlossSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            spacing: GlossSpacing.regular,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: GlossMetrics.lineGap,
                  children: [
                    if (title != null)
                      said(
                        title,
                        glossLetterpress(
                          theme.textTheme.label
                              .copyWith(color: so.foregroundColor ?? c.text)
                              .merge(so.textStyle),
                          c,
                        ),
                      ),
                    if (caption != null)
                      said(
                        caption,
                        theme.textTheme.secondary.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (details.count > 1)
                Text(
                  RawWidgetsLocalizations.of(context)
                      .positionLabel(details.index + 1, details.count),
                  style: theme.textTheme.secondary.copyWith(
                    color: c.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: GlossSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body.copyWith(
            color: theme.colors.textSecondary,
          ),
        ),
        GlossButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
