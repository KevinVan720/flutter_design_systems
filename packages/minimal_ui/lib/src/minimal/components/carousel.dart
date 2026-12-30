/// A carousel.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../glyphs.dart';
import '../component_themes.dart';
import '../helpers/edge_fade.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pagination.dart';

/// A carousel: one slide at a time, turned with a swipe, the arrow keys or the
/// buttons below.
///
/// With [autoplay] it also turns by itself, but not under the mouse, with the
/// focus, or when the device reduces motion.
///
/// ```dart
/// MinimalCarouselView(height: 220, children: [for (final photo in photos) MinimalMedia.photo(photo)])
/// ```
class MinimalCarouselView extends StatelessWidget {
  /// A carousel of [children].
  const MinimalCarouselView({
    super.key,
    required this.children,
    this.height,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplay,
    this.initialPage = 0,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The slides.
  final List<Widget> children;

  /// The height of the slides; null uses the style's size, or 200.
  final double? height;

  /// Each slide's share of the width. Below 1 the edges of the next ones show
  /// too.
  final double viewportFraction;

  /// Whether the first slide follows the last one.
  final bool loop;

  /// How long each slide shows before the next one; null doesn't turn by
  /// itself.
  final Duration? autoplay;

  /// The index of the first slide. Leave it at 0 with a [controller], which has
  /// its own.
  final int initialPage;

  /// Turns the slides from elsewhere, as a [PageController] does for a
  /// [PageView]. Dispose it yourself.
  ///
  /// ```dart
  /// MinimalCarouselView(
  ///   controller: pager,
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that shows.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it has buttons and dots under the slides.
  final bool showControls;

  /// The style of the slides' frame, over [MinimalComponentThemes.carousel].
  /// `padding` is around each slide; only the height of the size counts.
  ///
  /// Doesn't use `foregroundColor`, `textStyle`, `iconSize` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final so = RawStyleOf([style, t.components.carousel], const {});
    final shape = so.outlineOr(t, RawCorner.medium, t.shapes.medium);
    final slides = height ?? so.boxSize(const Size(0, 200)).height;
    final ground = so.backgroundColor;
    final lift = so.lift(t, null);
    final rim = so.borderSide(null, t.hairline);
    return RawCarousel(
      itemCount: children.length,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplay,
      onPageChanged: onPageChanged,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? words.carousel,
      slideLabel: words.slideOf,
      motion: context.minimalStill
          ? RawMotion.none
          : RawTimedMotion(
              duration: MinimalMotion.of(context).slow,
              curve: Curves.easeInOutCubic,
            ),
      itemBuilder: (context, i) => Padding(
        padding:
            so.paddingIn(context) ??
            EdgeInsets.symmetric(
              horizontal: viewportFraction < 1 ? MinimalSpacing.s4 : 0,
            ),
        child: minimalClip(shape, child: children[i]),
      ),
      layoutBuilder: (context, viewport, c) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: slides,
            decoration: ground == null && lift == null
                ? null
                : minimalFrame(shape, fill: ground, shadows: lift),
            foregroundDecoration: _wash(t, shape, c.focused, context),
            // The frame holds the shape, not only each slide: mid-swipe the
            // viewport's edge cuts the moving slide, and that cut keeps the
            // corners a slide at rest has. Peeking, the frame is no slide's:
            // it cuts the neighbours square and fades them at the cut (a
            // rounded cut ended their rims before their words).
            child: _rimmed(
              shape,
              rim,
              viewportFraction < 1
                  ? ClipRect(child: MinimalEdgeFade(child: viewport))
                  : minimalClip(shape, child: viewport),
            ),
          ),
          if (showControls && c.count > 1) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            // The dots stand between two equal sides, so they are centred on
            // the slides whatever controls stand at either end: a carousel
            // that plays lines its dots up with one that does not.
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: MinimalIconButton(
                      const MinimalGlyph(RawGlyph.chevronStart),
                      semanticLabel: words.previousSlide,
                      variant: MinimalIconButtonVariant.outline,
                      size: MinimalButtonSize.small,
                      onPressed: c.previous,
                    ),
                  ),
                ),
                // The long dot travels with the slides, mid-swipe too.
                ValueListenableBuilder<double>(
                  valueListenable: c.position,
                  builder: (context, at, _) => MinimalPageDots(
                    pageCount: c.count,
                    page: c.page,
                    position: at,
                    onPageChanged: c.goToPage,
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (c.togglePlay != null) ...[
                          MinimalIconButton(
                            Icon(
                              c.playing ? LucideIcons.pause : LucideIcons.play,
                            ),
                            semanticLabel: c.playing ? words.pause : words.play,
                            // One row of controls, one register: the
                            // arrows'.
                            variant: MinimalIconButtonVariant.outline,
                            size: MinimalButtonSize.small,
                            onPressed: c.togglePlay,
                          ),
                          const SizedBox.square(dimension: MinimalSpacing.s8),
                        ],
                        MinimalIconButton(
                          const MinimalGlyph(RawGlyph.chevronEnd),
                          semanticLabel: words.nextSlide,
                          variant: MinimalIconButtonVariant.outline,
                          size: MinimalButtonSize.small,
                          onPressed: c.next,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // The focus wash: the style's overlay for the state, else the look's
  // state layer.
  Decoration? _wash(
    MinimalThemeData t,
    OutlinedBorder shape,
    bool focused,
    BuildContext context,
  ) {
    final states = {if (focused) WidgetState.focused};
    final wash = RawStyleOf([
      style,
      t.components.carousel,
    ], states).resolvedOverlayColor;
    if (wash != null) return minimalFrame(shape, fill: wash);
    return minimalStateLayer(
      t,
      shape,
      states,
      gapColor: minimalBackgroundColor(context),
    );
  }

  // A rim over the slides, so a photograph and the frame share one edge.
  static Widget _rimmed(OutlinedBorder shape, BorderSide rim, Widget child) {
    if (rim == BorderSide.none) return child;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: minimalFrame(shape, side: rim),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loop'))
      ..add(
        DiagnosticsProperty<Duration>('autoplay', autoplay, defaultValue: null),
      )
      ..add(IntProperty('initialPage', initialPage, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showControls',
          value: showControls,
          ifFalse: 'showControls: false',
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
