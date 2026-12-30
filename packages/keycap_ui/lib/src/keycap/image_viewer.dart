/// An image viewer, and the small pictures that open it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'feedback.dart';
import 'route_theme.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at one of [images]. It fills the
/// space it is given.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: KeycapThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class KeycapThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const KeycapThumbnail({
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

  /// All images that the viewer shows.
  final List<RawViewerImage> images;

  /// Which of them this is.
  final int index;

  /// A widget in place of the small picture.
  final Widget? child;

  /// Called when it is pressed; null opens the viewer.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the title of the image.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The style; it overrides [KeycapThemeData.mediaStyle]. It is for the frame
  /// round the picture.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layers = [style, theme.mediaStyle];
    final walls = keycapWalls(theme, 40);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(
        math.max(0, theme.radius(RawCorner.small) - walls.side),
      ),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showKeycapImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      // The picture is printed on a cap, which goes down when it is pressed.
      builder: (context, states, picture) {
        final layered = RawStyleOf(layers, states);
        final face = layered.on(
          keycapKeyDecoration(theme, KeycapKind.alpha, states),
          theme.shapeScheme.corners,
        );
        return AnimatedKeycapCap(
          decoration: layered.depth == null
              ? face
              : face.copyWith(depth: layered.depth),
          walls: walls,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              math.max(0, theme.radius(RawCorner.small) - walls.side),
            ),
            child: child ?? picture,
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, and completes with the
/// index of the last one. The user swipes to the next one, zooms with two
/// fingers or a double tap, and closes it with a pull, Escape or the close
/// button.
///
/// It opens from the [KeycapThumbnail] of the image, if there is one.
/// [actionsBuilder] adds buttons at the top, such as to share the image.
///
/// ```dart
/// showKeycapImageViewer(context, images: const [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')])
/// ```
Future<int?> showKeycapImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = KeycapTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final dressed = keycapRouteTheme(context);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(const KeycapSpinner(size: 40)),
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

const double _headHeight = 68;

// How wide the words on the strip run at most.
const double _measure = 1040;

// The strip's height: its words grow with the reader's text.
double _footHeight(BuildContext context, KeycapThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * KeycapSpacing.medium +
      KeycapSpacing.tight +
      KeycapSpacing.small;
}

EdgeInsets _paddingOf(BuildContext context, Size size, KeycapThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 88.0 : 0.0;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    edge.top + _headHeight,
    math.max(side, edge.right),
    edge.bottom + _footHeight(context, theme),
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
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([theme.imageViewerStyle], const {});
    final ground = layered.backgroundColor ?? c.background;
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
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
        KeycapIconButton(
          icon: keycapGlyph(context, glyph),
          semanticLabel: label,
          onPressed: go,
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: ground),
        ),
        pictures,
        // The case over and under the picture, on which the signs and the words
        // are printed: a picture that is zoomed in goes under it.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: edge.top + _headHeight,
          child: shown(
            ColoredBox(
              color: ground,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  edge.left + KeycapSpacing.regular,
                  edge.top,
                  edge.right + KeycapSpacing.regular,
                  0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: KeycapSpacing.small,
                  children: [
                    ...?actionsBuilder?.call(context, details.index),
                    if (details.hasMouse) ...[
                      act(
                        RawGlyph.remove,
                        words.zoomOutTooltip,
                        details.zoomOut,
                      ),
                      act(RawGlyph.add, words.zoomInTooltip, details.zoomIn),
                    ],
                    act(RawGlyph.close, words.closeButtonLabel, details.close),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1) ...[
          PositionedDirectional(
            start: KeycapSpacing.regular,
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
            end: KeycapSpacing.regular,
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
            ColoredBox(
              color: ground,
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
    final theme = KeycapTheme.of(context);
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
          horizontal: KeycapSpacing.regular,
          vertical: KeycapSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KeycapSpacing.regular,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KeycapSpacing.tight,
                  children: [
                    if (title != null)
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.label
                            .copyWith(color: layered.foregroundColor ?? c.text)
                            .merge(layered.textStyle),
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
                KeycapWell(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KeycapSpacing.medium,
                    vertical: KeycapSpacing.tight,
                  ),
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .positionLabel(details.index + 1, details.count),
                    style: theme.textTheme.figure.copyWith(color: c.textMuted),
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
    final theme = KeycapTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: KeycapSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body,
        ),
        KeycapButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
