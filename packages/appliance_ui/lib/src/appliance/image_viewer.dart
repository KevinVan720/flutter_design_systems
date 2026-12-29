/// An image viewer, and the small pictures it opens from.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart';
import 'material.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/window.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: ApplianceThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class ApplianceThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const ApplianceThumbnail({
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

  /// This part's own style: `edge`, `side`, `shape`, `borderRadius` and `corners`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final inner = BorderRadius.circular(
      math.max(0, theme.radiusKey - ApplianceMetrics.windowInset),
    );
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: inner,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showApplianceImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      // The picture is set in a key, which goes down when it is pressed.
      builder: (context, states, picture) {
        final layered = RawStyleOf([style], states);
        final down = states.contains(WidgetState.pressed);
        final face = down
            ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
            : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
        return AnimatedApplianceSurface(
          decoration: layered
              .borderOn(applianceCornersOn(face, layered))
              .copyWith(
                focus: c.focus.withValues(alpha: applianceControlLight(states)),
              ),
          child: Padding(
            padding: const EdgeInsets.all(ApplianceMetrics.windowInset),
            child: ClipRRect(borderRadius: inner, child: child ?? picture),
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The picture lies on the housing, with what it shows and its place in the row
/// each in a display under it.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showApplianceImageViewer(context, images: const [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')])
/// ```
Future<int?> showApplianceImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = ApplianceTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    ApplianceTheme(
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
          dressed(const ApplianceProgressRing(size: 40)),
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
double _footHeight(BuildContext context, ApplianceThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * ApplianceSpacing.medium +
      ApplianceSpacing.tight +
      ApplianceSpacing.small;
}

EdgeInsets _paddingOf(
  BuildContext context,
  Size size,
  ApplianceThemeData theme,
) {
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
    final theme = ApplianceTheme.of(context);
    final layered = RawStyleOf([theme.imageViewerStyle], const {});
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
        ApplianceIconButton(
          icon: applianceGlyph(context, glyph, size: 20),
          semanticLabel: label,
          onPressed: go,
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: layered.backgroundColor == null
              ? const ApplianceHousing()
              : ColoredBox(color: layered.backgroundColor!),
        ),
        pictures,
        Positioned(
          left: edge.left + ApplianceSpacing.regular,
          right: edge.right + ApplianceSpacing.regular,
          top: edge.top,
          height: _headHeight,
          child: shown(
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: ApplianceSpacing.small,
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
            start: ApplianceSpacing.regular,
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
            end: ApplianceSpacing.regular,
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
            Padding(
              padding: EdgeInsets.only(
                left: edge.left,
                right: edge.right,
                bottom: edge.bottom,
              ),
              child: _Said(details: details, layered: layered),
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
    final theme = ApplianceTheme.of(context);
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
          horizontal: ApplianceSpacing.regular,
          vertical: ApplianceSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ApplianceSpacing.regular,
            children: [
              Expanded(
                child: title == null && caption == null
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: AlignmentDirectional.topStart,
                        // On glass of its own: a picture zoomed in lies under it.
                        child: applianceGlass(
                          theme,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ApplianceSpacing.medium,
                            vertical: ApplianceSpacing.tight,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: ApplianceSpacing.tight,
                            children: [
                              if (title != null)
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.label
                                      .copyWith(
                                        color:
                                            layered.foregroundColor ??
                                            c.onDisplay,
                                      )
                                      .merge(layered.textStyle),
                                ),
                              if (caption != null)
                                Text(
                                  caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.secondary.copyWith(
                                    color: applianceDisplayFaint(c, .8),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
              ),
              if (details.count > 1)
                applianceGlass(
                  theme,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ApplianceSpacing.medium,
                    vertical: ApplianceSpacing.tight,
                  ),
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .positionLabel(details.index + 1, details.count),
                    style: theme.textTheme.figure.copyWith(color: c.onDisplay),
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
    final theme = ApplianceTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: ApplianceSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body,
        ),
        ApplianceButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
