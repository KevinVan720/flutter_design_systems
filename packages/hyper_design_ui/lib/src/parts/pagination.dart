import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart' show hyperRowHover;

/// The pages of a long list, with an arrow at each end: the open one stands on
/// a pill.
///
/// Where the row has no room it leaves out pages, the ones far from the open
/// one first.
///
/// ```dart
/// HyperPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class HyperPagination extends StatelessWidget {
  /// [pageCount] pages with [page] open.
  const HyperPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The open page; the first is 0.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to open; null turns the row off.
  final ValueChanged<int>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.paginationStyle]: the feel, the pill and
  /// the figures.
  final HyperStyle? style;

  static const double _gap = 4;

  // The line of the keyboard lies inside a number: outside it there is a gap
  // of 4 to the next one.
  static const double _lineGap = -2.5;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, HyperTheme.of(context).paginationStyle];
    final part = HyperPart(context, layers, const {});
    final figures = part.theme.textTheme.control.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The last page's number is the widest: all figures have one width.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = RawTapTargets.of(context).inputOn() == RawInput.touch
        ? 44.0
        : 38.0;
    final wide = math.max(height, widest.width + 18);
    final tall = math.max(height, widest.height + 8);
    widest.dispose();
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        window: _windowFor(box.maxWidth, wide, tall),
        itemBuilder: (context, details) {
          final item = details.item;
          if (item.isGap) {
            return SizedBox(
              width: height,
              height: tall,
              child: Center(
                child: Text(
                  '…',
                  style: figures.copyWith(color: part.colors.inkMuted),
                ),
              ),
            );
          }
          return _number(
            HyperPart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
          );
        },
        stepBuilder: (context, details) => _arrow(
          HyperPart(context, layers, details.states),
          details.step,
          tall,
        ),
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  Widget _number(
    HyperPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    return HyperPressable(
      minSize: Size.zero,
      child: part.surface(
        HyperFace(
          fill: open
              ? (c.isDark ? c.chosen : part.ground.fillColor(c))
              : c.wash.withValues(alpha: 0),
          radius: size.height / 2,
          lineGap: _lineGap,
        ),
        hoverBy: hyperRowHover,
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: Text(
              written,
              maxLines: 1,
              style: part.text(figures, part.ink(open ? c.ink : c.inkMuted)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(HyperPart part, RawPageStep step, double size) =>
      HyperPressable(
        minSize: Size.zero,
        child: part.surface(
          HyperFace(
            fill: part.colors.wash.withValues(alpha: 0),
            radius: size / 2,
            lineGap: _lineGap,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: HyperIcon(
                step == RawPageStep.next
                    ? HyperIcons.chevronEnd
                    : HyperIcons.chevronStart,
                size: 18,
                applyTextScaling: false,
                color: part.iconInk(part.colors.ink),
              ),
            ),
          ),
        ),
      );

  RawPageWindow _windowFor(double width, double wide, double tall) {
    const windows = [
      RawPageWindow(),
      RawPageWindow(siblings: 0),
      RawPageWindow(siblings: 0, boundaries: 0),
      RawPageWindow.from(_openOnly),
    ];
    if (!width.isFinite) return windows.first;
    for (final window in windows) {
      final items = window.itemsFor(page, pageCount);
      var row = 2 * tall + (items.length + 1) * _gap;
      for (final item in items) {
        row += item.isGap ? tall : wide;
      }
      if (row <= width) return window;
    }
    return windows.last;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Which of a few pages is open, as a row of dots: the open one is longer and
/// in the accent.
///
/// ```dart
/// HyperPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class HyperPageDots extends StatelessWidget {
  /// [pageCount] dots with that of [page] longer.
  const HyperPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  });

  /// How many pages there are.
  final int pageCount;

  /// The open page; the first is 0.
  final int page;

  /// Called with the page of a dot that is pressed; null: they only show.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader says for a dot, given its page and how many there
  /// are.
  final String Function(int index, int count)? pageLabel;

  /// Its look over [HyperThemeData.pageDotsStyle]: the feel and the
  /// dots' face.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).pageDotsStyle];
    final change = onPageChanged;
    final reach = change == null
        ? const Size(18, 24)
        : RawTapTargets.of(context).sizeOn();
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    Widget cell(int index, Set<WidgetState> states) => ConstrainedBox(
      constraints: BoxConstraints(
        // The room between two dots is part of them, so that a finger finds
        // them.
        minWidth: math.max(18, reach.width),
        minHeight: reach.height,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: _dot(context, layers, states, open: index == page),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < pageCount; index++)
            if (change == null)
              Semantics(
                label: label(index),
                selected: index == page,
                child: cell(index, const {}),
              )
            else
              RawButton(
                onPressed: () => change(index),
                semanticLabel: label(index),
                semanticSelected: index == page,
                mouseCursor: HyperPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<HyperStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = HyperPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return HyperSprung(
      value: open ? 18 : 6,
      motion: HyperMotion.pill,
      builder: (context, width, dot) =>
          SizedBox(width: math.max(6, width), height: 6, child: dot),
      child: part.surface(
        HyperFace(fill: open ? part.accent : c.mark, radius: 3, lineGap: 4),
        rim: false,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
