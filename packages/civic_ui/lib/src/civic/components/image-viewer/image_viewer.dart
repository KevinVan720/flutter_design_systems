/// Images over the whole screen, one at a time, between a title and a foot that
/// says which one it is.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/focus_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/spring.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../spinner/spinner.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

/// A small picture that opens the image viewer at itself: one of [images], as
/// large as the box it is given.
///
/// The viewer opens out of it, and closes into the small picture of the image
/// shown last.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: CivicThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class CivicThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const CivicThumbnail({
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

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// This picture's style, over [CivicThemeData.imageStyle].
  /// Reads only `fill` (what is under the picture), `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.imageStyle], const {});
    final shape = civicShape(t, so, RawCorner.medium);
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
          () => showCivicImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => CivicFocusFrame(
        shown: states.contains(WidgetState.focused),
        shape: shape,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: shape, shadows: so.shadows),
          child: CivicSpringValue(
            value: states.contains(WidgetState.pressed)
                ? 1
                : states.contains(WidgetState.hovered)
                ? 0.5
                : 0,
            role: CivicMotionRole.press,
            effects: true,
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: shape,
                textDirection: Directionality.of(context),
              ),
              child: ColoredBox(
                color: so.backgroundColor ?? t.surface,
                child: child ?? picture,
              ),
            ),
            // A pointer greys it, as it does every surface that acts.
            builder: (context, over, child) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                color: t.onFocus.withValues(alpha: .24 * over.clamp(0.0, 1.0)),
                shape: shape.copyWith(side: so.side ?? BorderSide.none),
              ),
              child: child,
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The images stand on the page's background, between a bar with their title and
/// the buttons and a foot with their caption and which one it is. It opens out of
/// the image's [CivicThumbnail], where one is on the page, and closes into that
/// of the image shown last. [actionsBuilder] adds buttons to the bar (share,
/// delete) for the image shown.
///
/// ```dart
/// showCivicImageViewer(context, images: photos, actionsBuilder: (context, index) => [CivicIconButton(icon: const Icon(LucideIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
Future<int?> showCivicImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final t = context.civicTheme;
  final text = context.civicText;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    DefaultTextStyle(
      style: text.body.copyWith(color: t.textPrimary),
      child: child,
    ),
  );
  final hasFoot =
      images.length > 1 || images.any((image) => image.caption != null);
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final room = size.width > _wideFrom ? CivicSpacing.s24 : 0.0;
        return EdgeInsets.fromLTRB(
          math.max(room, edge.left),
          edge.top + _barHeight(context, t, text) + room,
          math.max(room, edge.right),
          room + (hasFoot ? _footHeight(context, t, text) + edge.bottom : 0),
        );
      },
      loadingBuilder: (context, progress) => dressed(const CivicSpinner()),
      errorBuilder: (context, retry) => dressed(_Failed(retry: retry)),
      layoutBuilder: (context, details, pictures) => dressed(
        _Layout(
          details: details,
          pictures: pictures,
          hasFoot: hasFoot,
          actionsBuilder: actionsBuilder,
        ),
      ),
    ),
  );
}

// From this width on there is room round a picture.
const double _wideFrom = 700;

double _lineOf(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 16) *
    (style.height ?? 1.3);

// Both bars grow with the reader's text: the title's by a line, the foot's by
// two of a caption.
double _barHeight(
  BuildContext context,
  CivicThemeData t,
  CivicTextTheme text,
) =>
    math.max(t.controlHeight, _lineOf(context, text.headingS)) +
    CivicSpacing.s16;

double _footHeight(
  BuildContext context,
  CivicThemeData t,
  CivicTextTheme text,
) =>
    (_stacks(context)
        ? 2 * _lineOf(context, text.bodySmall) +
              math.max(t.controlHeight, _lineOf(context, text.bodySmall))
        : math.max(t.controlHeight, 2 * _lineOf(context, text.bodySmall))) +
    CivicSpacing.s16;

// Large text on a phone: the caption over the whole width, the place under it.
bool _stacks(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.5 &&
    MediaQuery.sizeOf(context).width <= _wideFrom;

class _Layout extends StatelessWidget {
  const _Layout({
    required this.details,
    required this.pictures,
    required this.hasFoot,
    required this.actionsBuilder,
  });

  final RawImageViewerDetails details;
  final Widget pictures;
  final bool hasFoot;
  final List<Widget> Function(BuildContext context, int index)? actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([t.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final image = details.image;
    final ink = so.foregroundColor ?? t.textPrimary;
    final bar = so.backgroundColor ?? t.surface;
    // They fade when they are not wanted, and with the viewer.
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: FadeTransition(
          opacity: details.presence,
          child: CivicSpringValue(
            value: details.showsControls ? 1 : 0,
            role: CivicMotionRole.panel,
            effects: true,
            child: child,
            builder: (context, shown, child) =>
                Opacity(opacity: shown.clamp(0.0, 1.0), child: child),
          ),
        ),
      ),
    );
    Widget button(String label, RawGlyph glyph, VoidCallback? press) =>
        CivicIconButton(
          icon: CivicGlyph(glyph),
          semanticLabel: label,
          tooltip: label,
          onPressed: press,
        );
    final side = EdgeInsetsDirectional.fromSTEB(
      CivicSpacing.s16 + edge.left,
      CivicSpacing.s8,
      CivicSpacing.s8 + edge.right,
      CivicSpacing.s8,
    );
    final place = words.positionLabel(details.index + 1, details.count);
    final caption = ExcludeSemantics(
      child: Text(
        image.caption ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: text.bodySmall.copyWith(color: ink),
      ),
    );
    final which = [
      if (details.count > 1) ...[
        if (details.hasMouse)
          button(
            words.previousImageTooltip,
            RawGlyph.chevronStart,
            details.previous,
          ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _stacks(context) && !details.hasMouse
                ? 0
                : CivicSpacing.s8,
          ),
          child: ExcludeSemantics(
            child: Text(
              place,
              style: text.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
        ),
        if (details.hasMouse)
          button(words.nextImageTooltip, RawGlyph.chevronEnd, details.next),
      ],
    ];
    return IconTheme.merge(
      data: IconThemeData(color: ink),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: details.presence,
            child: ColoredBox(color: t.background),
          ),
          pictures,
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: shown(
              DecoratedBox(
                decoration: BoxDecoration(color: bar),
                child: Padding(
                  padding: EdgeInsets.only(top: edge.top),
                  child: SizedBox(
                    height: _barHeight(context, t, text),
                    child: Padding(
                      padding: side,
                      child: Row(
                        children: [
                          Expanded(
                            // The picture says it to a screen reader.
                            child: ExcludeSemantics(
                              child: Text(
                                image.title ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.headingS
                                    .merge(so.textStyle)
                                    .copyWith(color: ink),
                              ),
                            ),
                          ),
                          ...?actionsBuilder?.call(context, details.index),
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
                          button(
                            words.closeButtonLabel,
                            RawGlyph.close,
                            details.close,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (hasFoot)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: shown(
                DecoratedBox(
                  decoration: BoxDecoration(color: bar),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: edge.bottom),
                    child: SizedBox(
                      height: _footHeight(context, t, text),
                      child: Padding(
                        padding: side,
                        child: _stacks(context)
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: caption),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: which,
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: caption),
                                  const SizedBox(width: CivicSpacing.s16),
                                  ...which,
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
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
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s16,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: context.civicText.body.copyWith(
            color: context.civicTheme.textPrimary,
          ),
        ),
        CivicButton.secondary(
          onPressed: retry,
          child: Text(words.retryButtonLabel),
        ),
      ],
    );
  }
}
