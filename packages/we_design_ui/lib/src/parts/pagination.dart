import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Buttons for the pages of a long list.
///
/// When there is no space for all, it leaves out some between the first, the
/// current and the last one.
///
/// ```dart
/// WePagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class WePagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const WePagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The current page; the first is 0.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the page to open; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.paginationStyle].
  ///
  /// Doesn't use `iconSize`, `padding` and `minimumSize`.
  final WeStyle? style;

  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, WeTheme.of(context).paginationStyle];
    final part = WePart(context, layers, const {});
    final figures = part.type.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The last page's number is the widest: all figures have one width.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    const height = 40.0;
    final reach = RawTapTargets.of(context).sizeOn().height;
    final wide = math.max(height, widest.width + 16);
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
              width: height + _gap,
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
            WePart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
            reach: reach,
          );
        },
        stepBuilder: (context, details) => _arrow(
          WePart(context, layers, details.states),
          details.step,
          tall,
          reach,
        ),
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  Widget _number(
    WePart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
    required double reach,
  }) {
    final c = part.colors;
    return _cell(
      Size(size.width, reach),
      part.surface(
        WeFace(
          fill: open ? c.fill : const Color(0x00000000),
          veil: part.veil,
          radius: part.corners.control,
          // Its neighbours are close.
          focusGap: -2,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: Text(
              written,
              maxLines: 1,
              style: part.text(
                open ? figures.copyWith(fontWeight: FontWeight.w500) : figures,
                part.ink(c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Half the gap at each side is part of what is pressed.
  static Widget _cell(Size size, Widget face) =>
      WePressable(minSize: Size(size.width + _gap, size.height), child: face);

  Widget _arrow(WePart part, RawPageStep step, double size, double reach) =>
      _cell(
        Size(size, reach),
        part.surface(
          WeFace(veil: part.veil, radius: part.corners.control, focusGap: -2),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: WeIcon(
                step == RawPageStep.next ? WeIcons.arrow : WeIcons.chevronStart,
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
      var row = 2 * tall + (items.length + 2) * _gap;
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Dots that show which of a few pages is open.
///
/// ```dart
/// WePageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class WePageDots extends StatelessWidget {
  /// A dot for each of [pageCount] pages.
  const WePageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  });

  /// The number of pages.
  final int pageCount;

  /// The current page; the first is 0.
  final int page;

  /// Called with the page of the pressed dot; when null, the dots only show the
  /// page.
  final ValueChanged<int>? onPageChanged;

  /// The name of a dot for a screen reader; such as "Page 2 of 5" in the app's
  /// language when null.
  final String Function(int index, int count)? pageLabel;

  /// Its style, over [WeThemeData.pageDotsStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `borderRadius` and
  /// `mouseCursor`.
  final WeStyle? style;

  static const double _size = 8;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).pageDotsStyle];
    final change = onPageChanged;
    final reach = change == null
        ? const Size(16, 24)
        : RawTapTargets.of(context).sizeOn();
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    // The room between two dots is part of them, so that a finger finds them;
    // it is the same between any two.
    final beside = (math.max(16, reach.width) - _size) / 2;
    Widget cell(int index, Set<WidgetState> states) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: beside,
        vertical: (reach.height - _size) / 2,
      ),
      child: _dot(context, layers, states, open: index == page),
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
                mouseCursor: WePart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<WeStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = WePart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return WeSurface(
      face: part.face(
        WeFace(
          fill: open
              ? c.ink
              : part.isOver
              ? c.inkMuted
              : c.inkFaint,
          radius: double.infinity,
        ),
        rim: false,
      ),
      child: const SizedBox.square(dimension: _size),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
