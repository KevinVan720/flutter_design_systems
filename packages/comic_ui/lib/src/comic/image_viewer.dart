/// An image viewer, and the small pictures it opens from.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'frames.dart';
import 'ink.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/style_guard.dart';
import 'press.dart';
import 'styled.dart';
import 'tell.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: ComicThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class ComicThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const ComicThumbnail({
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

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// This part's own style.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style], const {});
    final shape = comicPartShape(t, look, RawCorner.medium);
    final side = comicBorderSide(t, look, t.colors.darkModeLine, 3);
    final inner = comicInsetShape(shape, side.width / 2);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: switch (inner) {
        RoundedRectangleBorder(:final borderRadius) => borderRadius.resolve(
          Directionality.of(context),
        ),
        _ => BorderRadius.zero,
      },
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showComicImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      // A panel to press: it stands on its print and sinks onto it.
      builder: (context, states, picture) => ComicPressMarks(
        states: states,
        holds: true,
        live: true,
        tint: false,
        plate: true,
        outline: WidgetStatePropertyAll(shape),
        look: comicStyleOf([style], states),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: shape,
              textDirection: Directionality.of(context),
            ),
            child: child ?? picture,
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// It is a page of the comic with one picture on it: its title is a caption,
/// what is said of it stands beside it, and the page is printed in fine dots.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showComicImageViewer(context, images: const [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')])
/// ```
Future<int?> showComicImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = ComicTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    ComicTheme(
      data: t,
      child: DefaultTextStyle(style: t.type.body, child: child),
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, t),
      loadingBuilder: (context, progress) =>
          dressed(const ComicCircularProgressIndicator(size: 44)),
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

// From this width on there is room for buttons beside a picture.
const double _wideFrom = 700;

const double _headHeight = 64;

// How wide the words under the picture run at most.
const double _measure = 1040;

// The room under the picture: its words grow with the reader's text.
double _footHeight(BuildContext context, ComicThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  // The caption's words, its edge and the room in it.
  return scaler.scale(12) * 1.4 +
      2 * ComicSpace.near +
      ComicSpace.close +
      ComicSpace.tight +
      scaler.scale(t.type.body.fontSize ?? 16) * (t.type.body.height ?? 1.45) +
      2 * ComicSpace.near;
}

EdgeInsets _paddingOf(BuildContext context, Size size, ComicThemeData t) {
  final edge = MediaQuery.paddingOf(context);
  final side = size.width > _wideFrom ? 88.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _headHeight,
    math.max(side, edge.right),
    edge.bottom + _footHeight(context, t),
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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([t.components.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    // The buttons and the words go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: ComicMotion.of(context).state,
          child: child,
        ),
      ),
    );
    Widget act(RawGlyph glyph, String label, VoidCallback? go) =>
        ComicIconButton(ComicGlyph(glyph), semanticLabel: label, onPressed: go);
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: RepaintBoundary(
            child: ColoredBox(
              color: look.backgroundColor ?? c.background,
              child: CustomPaint(
                painter: _Dots(
                  c.dotTint,
                  t.screen,
                  MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
          ),
        ),
        pictures,
        Positioned(
          left: edge.left + ComicSpace.near,
          right: edge.right + ComicSpace.near,
          top: edge.top,
          height: _headHeight,
          child: shown(
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: ComicSpace.close,
              children: [
                ...?actionsBuilder?.call(context, details.index),
                if (details.hasMouse) ...[
                  act(RawGlyph.remove, words.zoomOutTooltip, details.zoomOut),
                  act(RawGlyph.add, words.zoomInTooltip, details.zoomIn),
                ],
                act(RawGlyph.close, words.closeButtonLabel, details.close),
              ],
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: ComicSpace.room,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                act(
                  RawGlyph.chevronStart,
                  words.previousImageTooltip,
                  details.previous,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: ComicSpace.room,
            top: 0,
            bottom: 0,
            child: Center(
              child: shown(
                act(RawGlyph.chevronEnd, words.nextImageTooltip, details.next),
              ),
            ),
          ),
        ],
        Positioned(
          left: edge.left,
          right: edge.right,
          bottom: edge.bottom,
          child: shown(_Said(details: details, look: look)),
        ),
      ],
    );
  }
}

// What is said of the picture shown: its title in a caption with the words under
// it, and its place at the end.
class _Said extends StatelessWidget {
  const _Said({required this.details, required this.look});

  final RawImageViewerDetails details;
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: _measure),
        height: _footHeight(context, t),
        padding: const EdgeInsets.symmetric(
          horizontal: ComicSpace.gap,
          vertical: ComicSpace.near,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ComicSpace.gap,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ComicSpace.tight,
                  children: [
                    if (title != null)
                      ComicCaption(
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        free: true,
                      ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: comicTextStyle(t.type.body, look),
                      ),
                  ],
                ),
              ),
              if (details.count > 1)
                ComicCaption(
                  Text(
                    RawWidgetsLocalizations.of(context)
                        .positionLabel(details.index + 1, details.count),
                  ),
                  tone: ComicSpeaker.currentUser,
                  free: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// The page's fine dots.
class _Dots extends CustomPainter {
  const _Dots(this.color, this.screen, this.dpr);

  final Color color;
  final ComicScreen screen;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) => screen.paint(
    canvas,
    Offset.zero & size,
    color,
    dpr: dpr,
    pitch: 9,
    radius: 1.4,
  );

  @override
  bool shouldRepaint(_Dots old) =>
      old.color != color || old.screen != screen || old.dpr != dpr;
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: ComicSpace.gap,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.type.body,
        ),
        ComicButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
