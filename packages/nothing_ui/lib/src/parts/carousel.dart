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

/// Turns a [NothingCarousel] from outside.
///
/// {@category Containers}
typedef NothingCarouselController = RawCarouselController;

/// Pictures or cards, one at a time, with a dot for each under them. The dot
/// of the one that shows is longer.
///
/// It turns by a swipe, by its two buttons, by its dots and by the arrow
/// keys.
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
  /// [itemCount] slides from [itemBuilder].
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

  /// A slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns it from outside.
  final NothingCarouselController? controller;

  /// The slide it opens on.
  final int initialPage;

  /// How much of the width a slide takes; under 1 its neighbours show beside
  /// it.
  final double viewportFraction;

  /// Whether the last slide leads on to the first.
  final bool loop;

  /// How often it turns by itself; never when null. It waits while a pointer
  /// or the keyboard is on it, and when the reader asked for less motion.
  final Duration? autoplayInterval;

  /// Called with the slide it turns to.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether its buttons and dots stand under it.
  final bool showControls;

  /// How tall a slide is. When null it fills the height it is given, or takes
  /// 220 where that has no end.
  final double? height;

  /// Its look over [NothingThemeData.carouselStyle]: the corner of the slides
  /// and the dots under them.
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
