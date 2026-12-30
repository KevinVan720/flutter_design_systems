import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'pagination.dart';
import 'scroll_area.dart';

/// Changes the slide of a [NothingCarousel] from outside.
///
/// {@category Containers}
typedef NothingCarouselController = RawCarouselController;

/// Pictures or cards of which one is shown at a time, with buttons and dots
/// below to change it. It can be swiped, and the arrow keys change it too.
///
/// ```dart
/// NothingCarousel(
///   itemCount: rooms.length,
///   height: 220,
///   semanticLabel: 'Rooms',
///   itemBuilder: (context, index) => RoomPicture(rooms[index]),
/// )
/// ```
///
/// {@category Containers}
class NothingCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides, built by [itemBuilder].
  const NothingCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.height,
    this.style,
  });

  /// How many slides there are.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Changes the slide from outside.
  final NothingCarouselController? controller;

  /// The slide it starts with.
  final int initialPage;

  /// How much of the width a slide takes. Below 1 the next ones show beside it.
  final double viewportFraction;

  /// Whether the first slide comes after the last one.
  final bool loop;

  /// How often it changes by itself; null for never. It stops while the pointer
  /// or the focus is on it, and with reduced motion.
  final Duration? autoplayInterval;

  /// Called with the new slide.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it has buttons and dots below.
  final bool showControls;

  /// The height of a slide. Null fills the height there is, or takes 220 where
  /// that has no limit.
  final double? height;

  /// Its style, over [NothingThemeData.carouselStyle]: the corners of the
  /// slides and the dots.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).carouselStyle];
    final peeks = viewportFraction < 1;
    BorderRadiusGeometry corner(NothingPart part) =>
        part.look.borderRadius ??
        BorderRadius.circular(math.min(16, part.corners.card));
    return RawCarousel(
      itemCount: itemCount,
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      // Slides that show their neighbours have corners of their own; one that
      // fills the window is cut by the window's.
      slidePadding: EdgeInsets.symmetric(horizontal: peeks ? 5 : 0),
      clipBehavior: peeks ? Clip.hardEdge : Clip.none,
      itemBuilder: (context, index) => peeks
          ? ClipRRect(
              borderRadius: corner(NothingPart(context, layers, const {})),
              child: itemBuilder(context, index),
            )
          : itemBuilder(context, index),
      layoutBuilder: (context, viewport, controls) {
        final part = NothingPart(context, layers, {
          if (controls.focused) WidgetState.focused,
        });
        final window = NothingFocusFrame(
          part: part,
          radius: math.min(16, part.corners.card),
          child: peeks
              ? viewport
              : ClipRRect(borderRadius: corner(part), child: viewport),
        );
        return LayoutBuilder(
          builder: (context, box) {
            final foot = showControls
                ? _foot(context, layers, controls, box.maxWidth)
                : null;
            final tall = height ?? (box.hasBoundedHeight ? null : 220.0);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tall == null)
                  Expanded(child: window)
                else
                  SizedBox(height: math.max(0, tall), child: window),
                if (foot != null) ...[const SizedBox(height: 8), foot],
              ],
            );
          },
        );
      },
    );
  }

  Widget _foot(
    BuildContext context,
    List<NothingStyle?> layers,
    RawCarouselDetails controls,
    double room,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    // Where not every dot has room for a finger beside the two buttons, they
    // only show the page.
    final target = RawTapTargets.of(context).sizeOn().width;
    final presses =
        controls.count * math.max(18, target) + 16 <=
        room - 2 * math.max(44, target);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        NothingIconButton.plain(
          icon: const NothingIcon(NothingIcons.chevronStart),
          semanticLabel: words.previousPageTooltip,
          onPressed: controls.previous,
        ),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: NothingPageDots(
              pageCount: controls.count,
              page: controls.page,
              onPageChanged: presses ? controls.goToPage : null,
              style: nothingInnerStyle(layers),
            ),
          ),
        ),
        NothingIconButton.plain(
          icon: const NothingIcon(NothingIcons.chevronEnd),
          semanticLabel: words.nextPageTooltip,
          onPressed: controls.next,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1.0),
      )
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loops'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
