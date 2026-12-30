/// Slides that are turned one at a time.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../page-dots/page_dots.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Slides that are turned one at a time, with arrows and dots below them.
///
/// ```dart
/// LedgerCarousel(semanticLabel: 'Highlights', itemCount: 3, itemBuilder: (context, i) => Text('Slide $i'))
/// ```
class LedgerCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const LedgerCarousel({
    required this.itemCount,
    required this.itemBuilder,
    required this.semanticLabel,
    this.height = 180,
    this.viewportFraction = 1,
    this.controller,
    this.onPageChanged,
    this.style,
    super.key,
  }) : assert(itemCount >= 0),
       assert(height > 0),
       assert(viewportFraction > 0 && viewportFraction <= 1);

  /// How many slides there are.
  final int itemCount;

  /// Builds the slide at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height of a slide at the normal text size.
  final double height;

  /// How much of the width a slide takes; below 1, the next ones can be seen.
  final double viewportFraction;

  /// Turns the slides from your code, and tells which one is shown; null
  /// creates one.
  ///
  /// ```dart
  /// LedgerCarousel(
  ///   controller: pager,
  ///   semanticLabel: 'Photos',
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called when another slide is shown.
  final ValueChanged<int>? onPageChanged;

  /// Its style, over [LedgerComponentThemes.carousel]. `sideColor` is the line
  /// of the focus.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `textStyle`.
  final LedgerStyle? style;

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
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height))
      ..add(DoubleProperty('viewportFraction', viewportFraction))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.carousel], const {});
    final corners = ledgerRadius(t, so, RawCorner.small);
    final arrows = so.iconSize == null
        ? null
        : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize));
    return RawCarousel(
      itemCount: itemCount,
      semanticLabel: semanticLabel,
      viewportFraction: viewportFraction,
      onPageChanged: onPageChanged,
      controller: controller,
      motion: RawMotion.timed(
        duration: LedgerMotion.of(context).baseDuration,
        curve: Curves.easeInOutCubic,
      ),
      itemBuilder: (context, i) => Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            EdgeInsets.symmetric(
              horizontal: viewportFraction < 1 ? LedgerSpacing.s4 : 0,
            ),
        child: DecoratedBox(
          decoration: RawBoxDecoration(
            color: so.backgroundColor,
            borderRadius: corners,
            boxShadow: so.lift(null),
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: itemBuilder(context, i),
          ),
        ),
      ),
      layoutBuilder: (context, viewport, controls) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: LedgerSpacing.s12,
        children: [
          // The keyboard's focus: the double rule beneath the slide, as under
          // every other part. No frame.
          LedgerFocusRing(
            borderRadius: BorderRadius.zero,
            color: so.sideColor ?? t.textPrimary,
            shown: controls.focused,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: corners,
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
              ),
              child: ConstrainedBox(
                constraints: so.sized(
                  BoxConstraints.tightFor(
                    height: MediaQuery.textScalerOf(context).scale(height),
                  ),
                ),
                child: viewport,
              ),
            ),
          ),
          Row(
            children: [
              LedgerIconButton.outlined(
                // The button turns a left or right chevron in a right-to-left
                // page: back points to the reading start, on to the end.
                const LedgerRoleGlyph(
                  RawGlyph.chevronStart,
                  LucideIcons.chevronLeft,
                ),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .previousPageTooltip,
                size: LedgerIconButtonSize.small,
                tapAlignment: AlignmentDirectional.centerStart,
                onPressed: controls.previous,
                style: arrows,
              ),
              Expanded(
                child: Center(
                  child: LedgerPageDots(
                    pageCount: controls.count,
                    page: controls.page,
                    onChanged: controls.goToPage,
                  ),
                ),
              ),
              LedgerIconButton.outlined(
                const LedgerRoleGlyph(
                  RawGlyph.chevronEnd,
                  LucideIcons.chevronRight,
                ),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .nextPageTooltip,
                size: LedgerIconButtonSize.small,
                tapAlignment: AlignmentDirectional.centerEnd,
                onPressed: controls.next,
                style: arrows,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
