/// Images over the whole screen, one at a time, between two ruled strips.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'block.dart';
import 'button.dart';
import 'feedback.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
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
/// const AspectRatio(aspectRatio: 3 / 2, child: BrutalThumbnail(images: [RawViewerImage(AssetImage('images/walk.jpg'), title: 'A path through birch trees')], index: 0))
/// ```
class BrutalThumbnail extends StatelessWidget {
  /// The small picture of `images[index]`.
  const BrutalThumbnail({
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

  /// Its style, over [BrutalThemeData.mediaStyle].
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.mediaStyle];
    final shape = RawStyleOf(layers, const {}).outlineIn(theme) ?? theme.shape;
    final width = theme.borderWidth;
    final inner = brutalNestedOutline(shape, EdgeInsets.all(width));
    return RawThumbnail(
      images: images,
      index: index,
      borderRadius: inner is RoundedRectangleBorder
          ? inner.borderRadius.resolve(Directionality.of(context))
          : BorderRadius.zero,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed:
          onPressed ??
          () => showBrutalImageViewer(
            context,
            images: images,
            initialIndex: index,
          ),
      // A picture is a block to press: it stands on the hard shadow and sinks into
      // it.
      builder: (context, states, picture) {
        final so = RawStyleOf(layers, states);
        return AnimatedBrutalSurface(
          clipBehavior: Clip.antiAlias,
          decoration: so.form(
            BrutalSurfaceDecoration(
              fill: c.surface,
              border: so.ruleColor(c) ?? theme.ruleColor,
              foreground: c.foreground,
              shadow: theme.shadowColor,
              travel: brutalTravel(states),
              focus: states.contains(WidgetState.focused)
                  ? theme.focusColorOn(c.foreground)
                  : c.foreground.withValues(alpha: 0),
            ),
          ),
          child: child ?? picture,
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [images] over the whole app, one at a time, from the [initialIndex]th
/// on: turned with a swipe or the arrow keys, zoomed with a pinch, a double tap
/// or the wheel, put away with a pull, Escape, Space or its button. Completes
/// with the index of the image shown last.
///
/// The images stand on the page's own colour between two ruled strips, the lower one
/// with the title, the caption and the place. It opens out of the image's
/// [BrutalThumbnail], where one is on the page, and closes into that of the image
/// shown last.
/// [actionsBuilder] adds buttons to the bar (share, delete) for the image shown.
///
/// ```dart
/// showBrutalImageViewer(context, images: photos, actionsBuilder: (context, index) => [BrutalIconButton(icon: const Icon(LucideIcons.share), tooltip: 'Share', onPressed: () {})])
/// ```
Future<int?> showBrutalImageViewer(
  BuildContext context, {
  required List<RawViewerImage> images,
  int initialIndex = 0,
  List<Widget> Function(BuildContext context, int index)? actionsBuilder,
  ValueChanged<int>? onIndexChanged,
}) {
  final theme = BrutalTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    BrutalTheme(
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
          dressed(const BrutalSpinner(size: 40)),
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

const double _headHeight = 72;

// How wide the words on the lower strip run at most.
const double _measure = 1040;

// The lower strip's height: its words grow with the reader's text.
double _footHeight(BuildContext context, BrutalThemeData theme) {
  final scaler = MediaQuery.textScalerOf(context);
  double line(TextStyle style) =>
      scaler.scale(style.fontSize ?? 16) * (style.height ?? 1.4);
  return line(theme.textTheme.label) +
      line(theme.textTheme.secondary) +
      2 * BrutalSpacing.medium +
      BrutalSpacing.tight +
      theme.borderWidth;
}

EdgeInsets _paddingOf(BuildContext context, Size size, BrutalThemeData theme) {
  final edge = MediaQuery.paddingOf(context);
  final wide = size.width > _wideFrom;
  final side = wide ? 96.0 : 0.0;
  final clear = wide ? BrutalSpacing.large : 0.0;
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
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf([theme.imageViewerStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final edge = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width > _wideFrom;
    final rule = BorderSide(
      color: so.ruleColor(c) ?? theme.ruleColor,
      width: theme.borderWidth,
    );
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
    Widget turn(String label, RawGlyph glyph, VoidCallback? go) => Center(
      child: shown(
        BrutalIconButton(
          icon: brutalGlyph(context, glyph),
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
          child: ColoredBox(color: so.backgroundColor ?? c.paper),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(bottom: rule),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  top: edge.top,
                  left: edge.left + BrutalSpacing.medium,
                  right: edge.right + BrutalSpacing.medium,
                ),
                child: SizedBox(
                  height: _headHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: BrutalSpacing.medium,
                    children: [
                      ...?actionsBuilder?.call(context, details.index),
                      if (details.hasMouse) ...[
                        BrutalIconButton(
                          icon: brutalGlyph(context, RawGlyph.remove),
                          tooltip: words.zoomOutTooltip,
                          onPressed: details.zoomOut,
                        ),
                        BrutalIconButton(
                          icon: brutalGlyph(context, RawGlyph.add),
                          tooltip: words.zoomInTooltip,
                          onPressed: details.zoomIn,
                        ),
                      ],
                      BrutalIconButton(
                        icon: brutalGlyph(context, RawGlyph.close),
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
            start: BrutalSpacing.large,
            top: 0,
            bottom: 0,
            child: turn(
              words.previousImageTooltip,
              RawGlyph.chevronStart,
              details.previous,
            ),
          ),
          PositionedDirectional(
            end: BrutalSpacing.large,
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
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(top: rule),
              ),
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

// What the lower strip says of the image shown: its title and caption, and its
// place on a tag.
class _Said extends StatelessWidget {
  const _Said({required this.details, required this.so});

  final RawImageViewerDetails details;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final image = details.image;
    final title = image.title;
    final caption = image.caption;
    Widget said(String text, TextStyle style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: _measure),
        height: _footHeight(context, theme) - theme.borderWidth,
        padding: const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.regular,
          vertical: BrutalSpacing.medium,
        ),
        // The picture says all of it to a screen reader.
        child: ExcludeSemantics(
          child: Row(
            spacing: BrutalSpacing.regular,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: BrutalSpacing.tight,
                  children: [
                    if (title != null)
                      said(
                        title,
                        so
                            .text(theme.textTheme.label)
                            .copyWith(
                              color: so.foregroundColor ?? c.foreground,
                            ),
                      ),
                    if (caption != null)
                      said(
                        caption,
                        theme.textTheme.secondary.copyWith(color: c.textMuted),
                      ),
                  ],
                ),
              ),
              if (details.count > 1)
                BrutalTag(
                  Text(
                    RawWidgetsLocalizations.of(context)
                        .positionLabel(details.index + 1, details.count),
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
    final theme = BrutalTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: BrutalSpacing.regular,
      children: [
        Text(
          words.imageErrorLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.body,
        ),
        BrutalButton(onPressed: retry, child: Text(words.retryButtonLabel)),
      ],
    );
  }
}
