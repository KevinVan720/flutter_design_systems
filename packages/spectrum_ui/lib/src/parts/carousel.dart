import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'pagination.dart';
import 'scroll_area.dart';

/// The controller of a [SpectrumCarousel], to turn its pages from outside.
///
/// {@category Containers}
typedef SpectrumCarouselController = RawCarouselController;

/// Pages, such as pictures or cards, that are turned with a swipe, with the
/// buttons and dots below, or with the arrow keys.
///
/// ```dart
/// SpectrumCarousel(
///   itemCount: rooms.length,
///   height: 220,
///   semanticLabel: 'Rooms',
///   itemBuilder: (context, index) => RoomPicture(rooms[index]),
/// )
/// ```
///
/// {@category Containers}
class SpectrumCarousel extends StatelessWidget {
  /// A carousel with [itemCount] pages.
  const SpectrumCarousel({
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

  /// The number of pages.
  final int itemCount;

  /// Builds a page.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the pages from outside; null creates one.
  final SpectrumCarouselController? controller;

  /// The index of the page shown at first.
  final int initialPage;

  /// The width of a page, as a fraction of the carousel; below 1 the next pages
  /// are partly visible.
  final double viewportFraction;

  /// Whether the first page follows the last.
  final bool loop;

  /// The time after which it turns by itself; null for never. It waits while
  /// the pointer or the focus is on it, and never turns when the user asked for
  /// less motion.
  final Duration? autoplayInterval;

  /// Called with the index of the page when it changes.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons and dots are shown below it.
  final bool showControls;

  /// The height of a page; when null, the available height, or 220 where that
  /// has no limit.
  final double? height;

  /// Its style, over [SpectrumThemeData.carouselStyle].
  ///
  /// Uses only `borderRadius`, for the pages, and `mouseCursor`, for the dots.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).carouselStyle];
    final peeks = viewportFraction < 1;
    BorderRadiusGeometry corner(SpectrumPart part) =>
        part.look.borderRadius ?? BorderRadius.circular(part.corners.card);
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
              borderRadius: corner(SpectrumPart(context, layers, const {})),
              child: itemBuilder(context, index),
            )
          : itemBuilder(context, index),
      layoutBuilder: (context, viewport, controls) {
        final part = SpectrumPart(context, layers, {
          if (controls.focused) WidgetState.focused,
        });
        final window = SpectrumFocusFrame(
          part: part,
          radius: part.corners.card,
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
    List<SpectrumStyle?> layers,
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
        SpectrumActionButton.icon(
          quiet: true,
          icon: const SpectrumIcon(SpectrumIcons.chevronLeft),
          semanticLabel: words.previousPageTooltip,
          onPressed: controls.previous,
        ),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SpectrumPageDots(
              pageCount: controls.count,
              page: controls.page,
              onPageChanged: presses ? controls.goToPage : null,
              style: spectrumInnerStyle(layers),
            ),
          ),
        ),
        SpectrumActionButton.icon(
          quiet: true,
          icon: const SpectrumIcon(SpectrumIcons.chevronRight),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
