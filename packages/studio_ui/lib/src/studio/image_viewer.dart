/// Images over the whole screen, one at a time, between two faceplates.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'component_themes.dart';
import 'feedback.dart';
import 'glyphs.dart';
import 'pointer_light.dart';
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
/// const AspectRatio(aspectRatio: 3 / 2, child: StudioThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class StudioThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const StudioThumbnail({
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

  /// Its style, over [StudioComponentThemes.media].
  ///
  /// Reads only `fill` (the window's frame), `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf([style, theme.components.media], const {});
    const rim = StudioMetrics.recessInset - 1;
    final frame = so
        .on(c.recessDecoration.copyWith(radius: theme.radiusDisplay))
        .resolveCorners(theme);
    final outer = (frame.borderRadius ?? BorderRadius.circular(frame.radius))
        .resolve(Directionality.of(context));
    Radius less(Radius r) => Radius.circular(math.max(0, r.x - rim));
    final glass = BorderRadius.only(
      topLeft: less(outer.topLeft),
      topRight: less(outer.topRight),
      bottomLeft: less(outer.bottomLeft),
      bottomRight: less(outer.bottomRight),
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: glass,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showStudioImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => AnimatedStudioSurface(
        motion: theme.motion.lamp,
        decoration: frame.copyWith(focus: studioEdgeLight(c, states)),
        child: Padding(
          padding: const EdgeInsets.all(rim),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (child == null)
                picture
              else
                ClipRRect(borderRadius: glass, child: child),
              ClipRRect(
                borderRadius: glass,
                child: _Sheen(states: states),
              ),
            ],
          ),
        ),
      ),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// The glass over a small picture: a faint sheen across its top, brighter under
// the pointer, and a shade while it is pressed.
class _Sheen extends StatelessWidget {
  const _Sheen({required this.states});

  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final pressed = states.contains(WidgetState.pressed);
    final light = pressed
        ? 0.0
        : states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
        ? 0.34
        : 0.12;
    return AnimatedContainer(
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: Color.fromRGBO(0, 0, 0, pressed ? 0.18 : 0),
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
/// The images stand between two faceplates, the lower one with the title, the
/// caption and the place in a readout. It opens out of the image's
/// [StudioThumbnail], where one is on the page, and closes into that of the image
/// shown last.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showStudioImageViewer(context, images: photos, actionsBuilder: (context, index) => [StudioIconButton(icon: const Icon(LucideIcons.share), tooltip: 'Share', onPressed: () {})])
/// ```
Future<int?> showStudioImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = StudioTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    StudioTheme(
      data: theme,
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: theme.colors.legend),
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
          dressed(const StudioSpinner(size: 40)),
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

// From this width on there is room for keys beside a picture.
const double _wideFrom = 700;

const double _headHeight = 60;

// How wide the words on the lower plate run at most.
const double _measure = 1040;

// The lower plate's height: its words grow with the reader's text.
double _footHeight(BuildContext context, StudioThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * StudioSpacing.medium +
      StudioSpacing.hair;
}

EdgeInsets _paddingOf(BuildContext context, Size size, StudioThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 80.0 : 0.0;
  final clear = wide ? StudioSpacing.regular : 0.0;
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
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf([theme.components.imageViewer], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    // Both plates go when they are not wanted.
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
    Widget turn(String label, RawGlyph glyph, VoidCallback? go) => Center(
      child: shown(
        StudioIconButton(
          icon: StudioGlyph(glyph),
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
          child: ColoredBox(color: so.backgroundColor ?? c.chassis),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            _Faceplate(
              child: Padding(
                padding: EdgeInsets.only(
                  top: edge.top,
                  left: edge.left + StudioSpacing.medium,
                  right: edge.right + StudioSpacing.medium,
                ),
                child: SizedBox(
                  height: _headHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: StudioSpacing.small,
                    children: [
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        StudioIconButton(
                          icon: const StudioGlyph(RawGlyph.remove),
                          tooltip: words.zoomOutTooltip,
                          onPressed: details.zoomOut,
                        ),
                        StudioIconButton(
                          icon: const StudioGlyph(RawGlyph.add),
                          tooltip: words.zoomInTooltip,
                          onPressed: details.zoomIn,
                        ),
                      ],
                      StudioIconButton(
                        icon: const StudioGlyph(RawGlyph.close),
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
            start: StudioSpacing.regular,
            top: 0,
            bottom: 0,
            child: turn(
              words.previousImageTooltip,
              RawGlyph.chevronStart,
              details.previous,
            ),
          ),
          PositionedDirectional(
            end: StudioSpacing.regular,
            top: 0,
            bottom: 0,
            child: turn(
              words.nextImageTooltip,
              RawGlyph.chevronEnd,
              details.next,
            ),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: shown(
            _Faceplate(
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  bottom: edge.bottom,
                ),
                child: _Said(details: details, so: so),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// A plate across the screen, full bleed and brushed.
class _Faceplate extends StatelessWidget {
  const _Faceplate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return StudioSurface(
      decoration: StudioDecoration(
        fill: c.bar,
        fillLow: c.barLow,
        depth: StudioDepth.level,
        radius: 0,
        foreground: c.legend,
        brushed: true,
      ),
      child: StudioGroundScope(ground: StudioGround.plate, child: child),
    );
  }
}

// What the lower plate says of the image shown: its title and caption, and its
// place in a readout.
class _Said extends StatelessWidget {
  const _Said({required this.details, required this.so});

  final RawImageViewerDetails details;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    final ink = so.foregroundColor ?? c.legend;
    Widget said(String text, TextStyle style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: _measure),
        height: _footHeight(context, theme),
        padding: const EdgeInsets.symmetric(
          horizontal: StudioSpacing.regular,
          vertical: StudioSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            spacing: StudioSpacing.regular,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: StudioSpacing.hair,
                  children: [
                    if (title != null)
                      said(
                        title,
                        theme.textTheme.label
                            .copyWith(
                              color: ink,
                              shadows: theme.legend.shadows(c, ink),
                            )
                            .merge(so.textStyle),
                      ),
                    if (caption != null)
                      said(
                        caption,
                        theme.textTheme.secondary.copyWith(
                          color: c.legendMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (details.count > 1)
                StudioReadout(
                  RawWidgetsLocalizations.of(context)
                      .positionLabel(details.index + 1, details.count),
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
    final theme = StudioTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: StudioSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body.copyWith(color: theme.colors.legendMuted),
        ),
        StudioButton(Text(words.retryButtonLabel), onPressed: retry),
      ],
    );
  }
}
