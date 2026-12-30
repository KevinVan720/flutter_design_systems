/// Images over the whole screen, one at a time, under an app bar and over a
/// floating toolbar.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../motion.dart';
import '../parts/part_style.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'icon_buttons.dart';
import 'loading.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: ExpressiveThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class ExpressiveThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const ExpressiveThumbnail({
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// This picture's style, over [ExpressiveThemeData.imageTheme].
  ///
  /// Reads only `backgroundColor` (what is under the picture), `outline`,
  /// `side`, `shape` and `shadows`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(t.imageTheme, style);
    final shape = own.shape ?? t.shapes.large;
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: BorderRadius.circular(16),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showExpressiveImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      // Pressed, its corners open, as a card's do.
      builder: (context, states, picture) => ExpressiveSpringShape(
        value: states.contains(WidgetState.pressed)
            ? t.shapes.extraLarge
            : shape,
        motion: ExpressiveMotionKey.fastSpatial,
        child: child ?? picture,
        builder: (context, value, picture) {
          final outline = value is OutlinedBorder ? value : shape;
          final layer = t.stateLayers.layerOf(
            t.colors.onSurface,
            states.difference(const {WidgetState.focused}),
          );
          return ExpressiveFocusRingBox(
            focused: states.contains(WidgetState.focused),
            shape: outline,
            child: DecoratedBox(
              decoration: RawShapeDecoration(
                shape: outline,
                shadows: own.shadows,
              ),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  color: layer,
                  shape: outline.copyWith(
                    side:
                        own.side ??
                        (own.outline == null
                            ? BorderSide.none
                            : BorderSide(color: own.outline!)),
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: outline,
                    textDirection: Directionality.of(context),
                  ),
                  child: ColoredBox(
                    color: own.background ?? t.colors.surfaceContainerHighest,
                    child: SizedBox.expand(child: picture),
                  ),
                ),
              ),
            ),
          );
        },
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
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
/// The images stand on the page's surface, under an app bar with their words and
/// over a floating toolbar that says which one it is, with the buttons where
/// there is a mouse. It opens out of the image's [ExpressiveThumbnail], where one
/// is on the page, and closes into that of the image shown last.
/// [actionsBuilder] adds buttons to the app bar (share, delete) for the image
/// shown.
///
/// ```dart
/// showExpressiveImageViewer(context, images: photos, actionsBuilder: (context, index) => [ExpressiveIconButton(const Icon(ExpressiveSymbols.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showExpressiveImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = context.expressiveTheme;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(
      style: t.type.bodyLarge.copyWith(color: t.colors.onSurface),
      child: child,
    ),
  );
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final side = size.width > _wideFrom ? ExpressiveSpacing.s24 : 0.0;
        return EdgeInsets.fromLTRB(
          math.max(side, edge.left),
          edge.top + _barHeight(context, t),
          math.max(side, edge.right),
          edge.bottom +
              (images.length > 1 || size.width > _wideFrom
                  ? _toolbar + 2 * ExpressiveSpacing.s16
                  : ExpressiveSpacing.s16),
        );
      },
      loadingBuilder: (context, progress) =>
          dressed(const ExpressiveLoadingIndicator()),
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

// From this width on there is room round a picture.
const double _wideFrom = 700;

// The floating toolbar's height.
const double _toolbar = 64;

// The app bar's height, which grows with the reader's text: a title and a line
// under it.
double _barHeight(BuildContext context, ExpressiveThemeData t) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.43);
  return math.max(
    64,
    line(t.type.titleLarge) + line(t.type.labelLarge) + ExpressiveSpacing.s16,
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
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(t.imageViewerTheme, null);
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final image = details.image;
    final ink = own.foreground ?? c.onSurface;
    // The bars spring off the screen when they are not wanted, and in as the
    // viewer opens.
    Widget shown(Widget child, {required double from}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: FadeTransition(
          opacity: details.presence,
          child: ExpressiveSpringValue(
            value: details.showsControls ? 1 : 0,
            motion: ExpressiveMotionKey.defaultSpatial,
            child: child,
            builder: (context, in_, child) => Opacity(
              opacity: in_.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, from * (1 - in_)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    Widget button(String label, RawGlyph glyph, VoidCallback? press) =>
        ExpressiveIconButton(
          ExpressiveGlyph(glyph),
          semanticLabel: label,
          tooltip: label,
          onPressed: press,
        );
    final many = details.count > 1;
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: c.surface),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            from: -ExpressiveSpacing.s16,
            ColoredBox(
              color: own.background ?? c.surface,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ExpressiveSpacing.s4 + edge.left,
                  edge.top,
                  ExpressiveSpacing.s4 + edge.right,
                  0,
                ),
                child: SizedBox(
                  height: _barHeight(context, t),
                  child: Row(
                    children: [
                      button(
                        words.closeButtonLabel,
                        RawGlyph.close,
                        details.close,
                      ),
                      const SizedBox(width: ExpressiveSpacing.s4),
                      Expanded(
                        // The picture says both to a screen reader.
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (image.title case final title?)
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.type.titleLarge
                                      .merge(own.textStyle)
                                      .copyWith(color: ink),
                                ),
                              if (image.caption case final caption?)
                                Text(
                                  caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.type.labelLarge.copyWith(
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      ...?actionsBuilder?.call(context, details.index),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (many || details.hasMouse)
          Positioned(
            left: 0,
            right: 0,
            bottom: edge.bottom + ExpressiveSpacing.s16,
            child: Center(
              heightFactor: 1,
              child: shown(
                from: _toolbar,
                ExpressiveSurface(
                  shape: t.shapes.full,
                  color: c.primaryContainer,
                  contentColor: c.onPrimaryContainer,
                  shadowElevation: ExpressiveElevationLevel.level3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ExpressiveSpacing.s8,
                    ),
                    child: SizedBox(
                      height: details.hasMouse
                          ? _toolbar
                          : ExpressiveSpacing.s40,
                      child: IconTheme.merge(
                        data: IconThemeData(color: c.onPrimaryContainer),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (many && details.hasMouse)
                              button(
                                words.previousImageTooltip,
                                RawGlyph.back,
                                details.previous,
                              ),
                            if (many)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: ExpressiveSpacing.s8,
                                ),
                                child: ExcludeSemantics(
                                  child: Text(
                                    words.positionLabel(
                                      details.index + 1,
                                      details.count,
                                    ),
                                    style: t.type.labelLargeEmphasized.copyWith(
                                      color: c.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            if (many && details.hasMouse)
                              button(
                                words.nextImageTooltip,
                                RawGlyph.forward,
                                details.next,
                              ),
                            if (many && details.hasMouse)
                              const SizedBox(width: ExpressiveSpacing.s8),
                            if (details.hasMouse) ...[
                              button(
                                words.zoomOutTooltip,
                                RawGlyph.remove,
                                details.zoomOut,
                              ),
                              button(
                                words.zoomInTooltip,
                                RawGlyph.add,
                                details.zoomIn,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// What stands in the place of a picture that did not load.
class _Failed extends StatelessWidget {
  const _Failed({required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: ExpressiveSpacing.s12,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: t.type.bodyLarge.copyWith(color: t.colors.onSurfaceVariant),
        ),
        ExpressiveOutlinedButton(
          onPressed: retry,
          child: Text(words.retryButtonLabel),
        ),
      ],
    );
  }
}
