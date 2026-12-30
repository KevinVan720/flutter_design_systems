/// An image viewer over the whole screen, and the small pictures that open it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'display.dart' show CarbonSpinner;
import 'icons.dart';
import 'layer.dart';
import 'parts/styled.dart';
import 'route_theme.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawViewerImage;

// From this width on the words stand beside the picture: Carbon's lg
// breakpoint; and how wide they stand.
const double _wideFrom = 1056, _panel = 320;

/// A small picture that opens the image viewer when pressed. It fills the space
/// it is given, so put it in a box of a fixed size or shape.
///
/// ```dart
/// const AspectRatio(aspectRatio: 3 / 2, child: CarbonThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
///
/// {@category Lists and data}
class CarbonThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const CarbonThumbnail({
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

  /// All the images that the viewer shows.
  final List<RawViewerImage> images;

  /// Which of the [images] this is.
  final int index;

  /// A small picture of your own, in place of the image itself.
  final Widget? child;

  /// Called when pressed; null opens the viewer.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses the image's title.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CarbonThemeData.mediaStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final frame = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(fill: CarbonLayer.nextOf(context)),
      corners: const RawCorners.all(RawCorner.none),
    );
    final direction = Directionality.of(context);
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: frame.radii.resolve(direction),
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showCarbonImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      builder: (context, states, picture) => CarbonFocusBorder(
        shown: states.contains(WidgetState.focused),
        filled: true,
        child: CarbonFrame(
          decoration: frame,
          child: ClipPath(
            clipper: CarbonDecorationClipper(frame, direction),
            child: Stack(
              fit: StackFit.expand,
              children: [
                child ?? picture,
                // Carbon's clickable tile image: the pointer dims it.
                AnimatedOpacity(
                  opacity: states.contains(WidgetState.pressed)
                      ? .24
                      : states.contains(WidgetState.hovered)
                      ? .12
                      : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : CarbonMotion.fast01,
                  child: ColoredBox(color: c.backgroundInverse),
                ),
              ],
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, starting at
/// [initialIndex]. Returns the index of the image that was shown last.
///
/// People swipe or use the arrow keys for the next image, and pinch, double-tap
/// or scroll to zoom. [actionsBuilder] adds buttons for the image shown, such
/// as one to share it.
///
/// ```dart
/// showCarbonImageViewer(context, images: photos, actionsBuilder: (context, index) => [CarbonIconButton(icon: const CarbonIcon(CarbonIcons.share), semanticLabel: 'Share', onPressed: () {})])
/// ```
///
/// {@category Overlays}
Future<int?> showCarbonImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = CarbonTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themed = carbonRouteTheme(context);
  Widget dressed(Widget child) => themed(CarbonLayer(level: 0, child: child));
  return navigator.push(
    RawImageViewerRoute(
      images: images,
      initialIndex: initialIndex,
      onIndexChanged: onIndexChanged,
      paddingOf: (context, size) => _paddingOf(context, size, theme),
      loadingBuilder: (context, progress) =>
          dressed(CarbonSpinner(size: 32, value: progress)),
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

// A key of the viewer: Carbon's 48 square.
const double _key = 48;

// The words' panel under the picture where it does not fit beside it: its
// title on a line, its caption on two, and the row of keys.
double _footHeight(BuildContext context, CarbonThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.43);
  return line(theme.textTheme.headingCompact01) +
      2 * line(theme.textTheme.bodyCompact01) +
      CarbonSpacing.spacing02 +
      2 * CarbonSpacing.spacing05;
}

EdgeInsets _paddingOf(BuildContext context, Size size, CarbonThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  if (size.width < _wideFrom) {
    return EdgeInsets.fromLTRB(
      edge.left,
      edge.top + _key,
      edge.right,
      edge.bottom + _footHeight(context, theme),
    );
  }
  const room = CarbonSpacing.spacing07;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return EdgeInsets.fromLTRB(
    room + (rtl ? _panel : 0) + edge.left,
    room + edge.top,
    room + (rtl ? 0 : _panel) + edge.right,
    room + edge.bottom,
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([theme.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width >= _wideFrom;
    final still = rawReduceMotionOf(context);
    final panel = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(fill: c.layer01),
      corners: const RawCorners.all(RawCorner.none),
    );
    // The words and the keys go off the screen when they are not wanted.
    Widget shown(Widget child, {required Offset from}) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: details.showsControls ? 1 : 0),
          duration: still ? Duration.zero : CarbonMotion.moderate02,
          curve: CarbonMotion.entranceCurve,
          child: child,
          builder: (context, in_, child) => Opacity(
            opacity: in_,
            child: Transform.translate(offset: from * (1 - in_), child: child),
          ),
        ),
      ),
    );
    Widget key(String label, RawGlyph glyph, VoidCallback? press) =>
        CarbonIconButton(
          icon: carbonGlyph(context, glyph),
          semanticLabel: label,
          onPressed: press,
        );
    final place = details.count > 1
        ? Text(
            words.positionLabel(details.index + 1, details.count),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyCompact01.tabular.copyWith(
              color: c.textSecondary,
            ),
          )
        : const SizedBox.shrink();
    final tools = [
      ...?actionsBuilder?.call(context, details.index),
      if (details.hasMouse) ...[
        key(words.zoomOutTooltip, RawGlyph.remove, details.zoomOut),
        key(words.zoomInTooltip, RawGlyph.add, details.zoomIn),
      ],
      key(words.closeButtonLabel, RawGlyph.close, details.close),
    ];
    final image = details.image;
    Widget copy({int? titleLines, int? captionLines}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: wide ? CarbonSpacing.spacing04 : CarbonSpacing.spacing02,
      children: [
        if (image.title case final title?)
          Text(
            title,
            maxLines: titleLines,
            overflow: titleLines == null ? null : TextOverflow.ellipsis,
            style:
                (wide
                        ? theme.textTheme.heading03
                        : theme.textTheme.headingCompact01)
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.textPrimary),
          ),
        if (image.caption case final caption?)
          Text(
            caption,
            maxLines: captionLines,
            overflow: captionLines == null ? null : TextOverflow.ellipsis,
            style:
                (wide ? theme.textTheme.body01 : theme.textTheme.bodyCompact01)
                    .copyWith(color: c.textSecondary),
          ),
      ],
    );
    final turns = details.hasMouse && details.count > 1;
    final previous = key(
      words.previousImageTooltip,
      RawGlyph.chevronStart,
      details.previous,
    );
    final next = key(words.nextImageTooltip, RawGlyph.chevronEnd, details.next);
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: c.background),
        ),
        pictures,
        if (wide)
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: _panel,
            child: shown(
              from: Offset(
                Directionality.of(context) == TextDirection.rtl ? -32 : 32,
                0,
              ),
              CarbonFrame(
                decoration: panel,
                child: CarbonLayer(
                  level: 1,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: edge.top,
                      bottom: edge.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: tools,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(
                              CarbonSpacing.spacing05,
                            ),
                            // The picture says both to a screen reader.
                            child: ExcludeSemantics(child: copy()),
                          ),
                        ),
                        if (details.count > 1)
                          CarbonRule(
                            color: c.borderSubtle01,
                            side: CarbonSide.top,
                            child: SizedBox(
                              height: math.max(
                                _key,
                                RawTapTargets.of(context).sizeOn().height,
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: CarbonSpacing.spacing05,
                                  ),
                                  Expanded(
                                    child: ExcludeSemantics(child: place),
                                  ),
                                  if (turns) ...[previous, next],
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        else ...[
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: shown(
              from: const Offset(0, -16),
              ColoredBox(
                color: panel.fill ?? c.layer01,
                child: Padding(
                  padding: EdgeInsets.only(top: edge.top),
                  child: SizedBox(
                    height: _key,
                    child: Row(
                      children: [
                        const SizedBox(width: CarbonSpacing.spacing05),
                        Expanded(child: ExcludeSemantics(child: place)),
                        if (turns) ...[previous, next],
                        ...tools,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (image.title != null || image.caption != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: shown(
                from: const Offset(0, 16),
                CarbonFrame(
                  decoration: panel,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      CarbonSpacing.spacing05,
                      CarbonSpacing.spacing05,
                      CarbonSpacing.spacing05,
                      CarbonSpacing.spacing05 + edge.bottom,
                    ),
                    child: ExcludeSemantics(
                      child: copy(titleLines: 1, captionLines: 2),
                    ),
                  ),
                ),
              ),
            ),
        ],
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
    final theme = CarbonTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: CarbonSpacing.spacing05,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body01.copyWith(
            color: theme.colors.textSecondary,
          ),
        ),
        CarbonButton.tertiary(
          onPressed: retry,
          child: Text(words.retryButtonLabel),
        ),
      ],
    );
  }
}
