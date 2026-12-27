/// An image viewer, and the small pictures it opens from.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'feedback.dart';
import 'hud_marks.dart';
import 'label.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: CyberdeckThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class CyberdeckThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const CyberdeckThumbnail({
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

  /// This part's style, over [CyberdeckThemeData.mediaStyle]: `fill`, `edge`, `side`, `shape`,
  /// `borderRadius` and `corners`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.mediaStyle, theme.cardStyle];
    final rest = RawStyleOf(layers, const {});
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: rest.corners,
      shape: rest.shape,
      borderRadius: rest.borderRadius,
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.zero,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showCyberdeckImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) {
        final layered = RawStyleOf(layers, states);
        final near =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final lit = c.brightness == Brightness.dark ? c.fill : c.fillEdge;
        return CyberdeckPips(
          shown: states.contains(WidgetState.focused),
          color: c.focusMark,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: cyberdeckEdged(
                border,
                layered.side,
                color: near ? lit : layered.sideColor ?? c.edge,
                width: near ? theme.stroke * 2 : theme.stroke,
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: border,
                textDirection: Directionality.of(context),
              ),
              child: child ?? picture,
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The picture stands between brackets on the screen's own background, and a
/// strip under it reads what it shows and its place in the row.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showCyberdeckImageViewer(context, images: const [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')])
/// ```
Future<int?> showCyberdeckImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = CyberdeckTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    CyberdeckTheme(
      data: theme,
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(const CyberdeckSpinner(size: 40)),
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

const double _headHeight = 60;

// How wide the words on the strip run at most.
const double _measure = 1040;

// The strip's height: its words grow with the reader's text.
double _footHeight(BuildContext context, CyberdeckThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * CyberdeckSpacing.medium +
      CyberdeckSpacing.tight +
      theme.stroke;
}

// What the picture keeps clear of the frame's brackets.
const double _bracketRoom = 18;

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  CyberdeckThemeData theme,
) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 88.0 : 0.0;
  final clear = wide ? _bracketRoom : 0.0;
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([theme.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final line = layered.side?.color ?? layered.sideColor ?? c.edge;
    // The strips and the buttons go when they are not wanted.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: const Duration(milliseconds: 140),
          child: child,
        ),
      ),
    );
    Widget act(RawGlyph glyph, String label, VoidCallback? go) =>
        CyberdeckIconButton(
          icon: cyberdeckGlyph(context, glyph),
          semanticLabel: label,
          outlined: true,
          onPressed: go,
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: layered.backgroundColor ?? c.background),
        ),
        if (wide)
          Positioned.fill(
            left: 88 - _bracketRoom,
            right: 88 - _bracketRoom,
            top: edge.top + _headHeight,
            bottom: edge.bottom + _footHeight(context, theme),
            child: IgnorePointer(
              child: shown(CustomPaint(painter: _Brackets(line))),
            ),
          ),
        pictures,
        Positioned(
          left: edge.left + CyberdeckSpacing.regular,
          right: edge.right + CyberdeckSpacing.regular,
          top: edge.top,
          height: _headHeight,
          child: shown(
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: CyberdeckSpacing.small,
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
            start: CyberdeckSpacing.regular,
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
            end: CyberdeckSpacing.regular,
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
          left: 0,
          right: 0,
          bottom: 0,
          child: shown(
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.well,
                border: Border(
                  top: BorderSide(color: line, width: theme.stroke),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: edge.left,
                  right: edge.right,
                  bottom: edge.bottom,
                ),
                child: _Said(details: details, layered: layered),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// What is said of the picture shown, and its place at the end of the strip.
class _Said extends StatelessWidget {
  const _Said({required this.details, required this.layered});

  final RawImageViewerDetails details;
  final RawStyleOf layered;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: _measure),
        height: _footHeight(context, theme),
        padding: const EdgeInsets.symmetric(
          horizontal: CyberdeckSpacing.regular,
          vertical: CyberdeckSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CyberdeckSpacing.regular,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CyberdeckSpacing.tight,
                  children: [
                    if (title != null)
                      Text(
                        cyberdeckLettered(
                          theme,
                          title,
                          Localizations.maybeLocaleOf(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: cyberdeckTextOf(
                          cyberdeckLabelStyle(
                            context,
                            theme.textTheme.label.copyWith(
                              color: layered.foregroundColor ?? c.text,
                            ),
                          ),
                          layered.textStyle,
                        ),
                      ),
                    if (caption != null)
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (details.count > 1)
                Text(
                  RawWidgetsLocalizations.of(context)
                      .positionLabel(details.index + 1, details.count),
                  style: theme.textTheme.mono.copyWith(
                    color: c.brightness == Brightness.dark
                        ? c.fill
                        : c.fillEdge,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// A bracket at each corner of the room the picture has.
class _Brackets extends CustomPainter {
  const _Brackets(this.color);

  final Color color;

  static const double _arm = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final (x, dx) in [(0.0, 1.0), (size.width, -1.0)]) {
      for (final (y, dy) in [(0.0, 1.0), (size.height, -1.0)]) {
        canvas
          ..drawRect(
            Rect.fromPoints(Offset(x, y), Offset(x + dx * _arm, y + dy * 2)),
            paint,
          )
          ..drawRect(
            Rect.fromPoints(Offset(x, y), Offset(x + dx * 2, y + dy * _arm)),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_Brackets old) => old.color != color;
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: CyberdeckSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body,
        ),
        CyberdeckButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
