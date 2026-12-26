/// Images in a window over the whole screen, one at a time.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'acts.dart';
import 'chrome_metrics.dart';
import 'component_themes.dart';
import 'controls.dart';
import 'frames.dart';
import 'glyphs.dart';
import 'parts/common.dart';
import 'parts/marks.dart';
import 'pixels.dart';
import 'press.dart';
import 'tell.dart';
import 'theme.dart';
import 'tokens.dart';
import 'tone.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: RetroDesktopThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class RetroDesktopThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const RetroDesktopThumbnail({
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

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// Its style, over [RetroDesktopThemeData.cardTheme].
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius` and `corners`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final so = RawStyleOf([style, t.cardTheme], const {});
    final shape = t.shapes
        .styled(
          so.shape,
          t.shapes.medium,
          radius: so.borderRadius,
          corners: so.corners,
          textDirection: Directionality.of(context),
        )
        .copyWith(
          side:
              so.side ??
              BorderSide(
                color: so.sideColor ?? c.control,
                width: t.strokes.regular,
              ),
        );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: switch (shape) {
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
          () => showRetroDesktopImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => RetroDesktopHighlight(
        shape: shape,
        focused: states.contains(WidgetState.focused),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: shape,
            // Chosen, a picture darkens in the highlight, as an icon does.
            color: states.contains(WidgetState.pressed)
                ? c.highlightDark.withValues(alpha: .5)
                : null,
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape),
            child: SizedBox.expand(child: child ?? picture),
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// A window over the whole screen: the image's title in its bar, the buttons under
/// it, the image in a well, the caption and the place in the status bar. It opens
/// out of the image's [RetroDesktopThumbnail], where one is on the page, and closes
/// into that of the image shown last.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showRetroDesktopImageViewer(context, images: photos, actionsBuilder: (context, index) => [RetroDesktopIconButton(const Icon(LucideIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showRetroDesktopImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = RetroDesktopTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    RetroDesktopTheme(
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
      paddingOf: (context, size) =>
          _paddingOf(context, size, theme, actions: actionsBuilder != null),
      loadingBuilder: (context, progress) =>
          dressed(const RetroDesktopCircularProgressIndicator()),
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

// From this width on a caption has room on one line, and there is room for a
// row of buttons.
const double _wideFrom = 700;

// The room round the well and round a row of buttons.
const double _margin = RetroDesktopSpacing.s8;

// How tall a line of [style] stands at the reader's text size.
double _line(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
    (style.height ?? 1.3);

double _barHeight(BuildContext context, RetroDesktopThemeData t) => math.max(
  RetroDesktopChromeMetrics.touchOf(context)
      ? RetroDesktopChromeMetrics.targetOf(context)
      : t.chisel
      ? 22
      : 24,
  _line(context, t.textTheme.chrome) + (t.chisel ? 6 : 8),
);

// A mouse needs buttons to turn and to zoom by, and an app may add its own.
bool _hasTools(BuildContext context, Size size, {required bool actions}) =>
    actions ||
    size.width > _wideFrom ||
    !RetroDesktopChromeMetrics.touchOf(context);

double _toolsHeight(BuildContext context) =>
    math.max(30, RetroDesktopChromeMetrics.targetOf(context)) + _margin;

double _statusHeight(
  BuildContext context,
  Size size,
  RetroDesktopThemeData t,
) =>
    _line(context, t.textTheme.caption) * (size.width > _wideFrom ? 1 : 2) +
    RetroDesktopSpacing.s12;

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  RetroDesktopThemeData t, {
  required bool actions,
}) {
  final edge = MediaQuery.paddingOf(context);
  return EdgeInsets.fromLTRB(
    edge.left + _margin,
    edge.top +
        _barHeight(context, t) +
        (_hasTools(context, size, actions: actions)
            ? _toolsHeight(context)
            : 0) +
        _margin,
    edge.right + _margin,
    edge.bottom + _statusHeight(context, size, t) + _margin,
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
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final so = RawStyleOf([t.imageViewerTheme], const {});
    final fill = so.backgroundColor ?? c.platinum;
    final edge = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    final actions = actionsBuilder != null;
    final well = _paddingOf(context, size, t, actions: actions);
    // The window's bars go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: Duration.zero,
          child: child,
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: well,
              child: retroDesktopSunkenBox(
                context,
                states: const {},
                padding: EdgeInsets.zero,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            ColoredBox(
              color: fill,
              child: Padding(
                padding: EdgeInsets.only(
                  top: edge.top,
                  left: edge.left,
                  right: edge.right,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The picture says its title to a screen reader.
                    retroDesktopTitleBar(
                      title: Text(
                        details.image.title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onClose: details.close,
                      header: false,
                    ),
                    if (_hasTools(context, size, actions: actions))
                      _Tools(details: details, actionsBuilder: actionsBuilder),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: shown(
            ColoredBox(
              color: fill,
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left + _margin,
                  right: edge.right + _margin,
                  bottom: edge.bottom,
                ),
                child: SizedBox(
                  height: _statusHeight(context, size, t),
                  child: _Status(details: details, so: so),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// The window's buttons: back and on, smaller and larger, and the app's own at
// the end.
class _Tools extends StatelessWidget {
  const _Tools({required this.details, required this.actionsBuilder});

  final RawImageViewerDetails details;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    Widget tool(RawGlyph glyph, String label, VoidCallback? onPressed) =>
        RetroDesktopIconButton(
          RetroDesktopGlyph(glyph),
          semanticLabel: label,
          onPressed: onPressed,
        );
    return SizedBox(
      height: _toolsHeight(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_margin, _margin, _margin, 0),
        child: Row(
          spacing: RetroDesktopSpacing.s4,
          children: [
            if (details.hasMouse) ...[
              if (details.count > 1) ...[
                tool(
                  RawGlyph.chevronStart,
                  words.previousImageTooltip,
                  details.previous,
                ),
                tool(RawGlyph.chevronEnd, words.nextImageTooltip, details.next),
                const SizedBox(width: RetroDesktopSpacing.s4),
              ],
              tool(RawGlyph.remove, words.zoomOutTooltip, details.zoomOut),
              tool(RawGlyph.add, words.zoomInTooltip, details.zoomIn),
            ],
            const Spacer(),
            ...?actionsBuilder?.call(context, details.index),
          ],
        ),
      ),
    );
  }
}

// The status bar: the caption, and the image's place. The PC's bar has a sunken
// pane for each; on the Mac a line parts them.
class _Status extends StatelessWidget {
  const _Status({required this.details, required this.so});

  final RawImageViewerDetails details;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final style = t.textTheme.caption
        .copyWith(color: so.foregroundColor ?? c.text)
        .merge(so.textStyle);
    Widget pane(Widget child) => t.chisel
        ? RetroDesktopPixelPaint(
            painter: _Pane(c),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s6,
              ),
              child: child,
            ),
          )
        : child;
    return Padding(
      padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
      // The picture says all of it to a screen reader.
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: pane(
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    details.image.caption ?? '',
                    maxLines: wide ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
              ),
            ),
            if (details.count > 1) ...[
              if (t.chisel)
                const SizedBox(width: RetroDesktopSpacing.s2)
              else
                Container(
                  width: t.strokes.hairline,
                  margin: const EdgeInsets.symmetric(
                    horizontal: RetroDesktopSpacing.s10,
                    vertical: RetroDesktopSpacing.s4,
                  ),
                  color: c.bevelDark,
                ),
              pane(
                Center(
                  widthFactor: 1,
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .positionLabel(details.index + 1, details.count),
                    style: style,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// A pane of the PC's status bar, a pixel deep.
class _Pane extends RetroDesktopPixelPainter {
  const _Pane(this.colors);

  final RetroDesktopColors colors;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) =>
      px.bevel(Offset.zero & size, colors.bevelDark, colors.bevelLight);

  @override
  bool shouldRepaint(_Pane old) => old.colors != colors;
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: RetroDesktopSpacing.s12,
      children: [
        retroDesktopAlertArt(t, RetroDesktopTone.warning),
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.textTheme.body.copyWith(color: t.colors.text),
        ),
        RetroDesktopButton(Text(words.retryButtonLabel), onPressed: retry),
      ],
    );
  }
}
