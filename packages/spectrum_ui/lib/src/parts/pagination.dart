import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The pages of a long list, with an arrow at each end: the open one is
/// filled.
///
/// Where the row has no room it leaves out pages, the ones far from the open
/// one first.
///
/// ```dart
/// SpectrumPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumPagination extends StatelessWidget {
  /// [pageCount] pages with [page] open.
  const SpectrumPagination({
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

  /// Its look over [SpectrumThemeData.paginationStyle]: the faces and
  /// the figures.
  final SpectrumStyle? style;

  // As between Spectrum's own buttons in a row: the ring round one keeps off the
  // next.
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, SpectrumTheme.of(context).paginationStyle];
    final part = SpectrumPart(context, layers, const {});
    final figures = spectrumWeight(
      part.words,
      500,
    ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // The last page's number is the widest, as the figures are all as wide.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = part.height;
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
                  style: figures.copyWith(color: part.colors.subdued),
                ),
              ),
            );
          }
          return _number(
            SpectrumPart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
          );
        },
        stepBuilder: (context, details) => _arrow(
          SpectrumPart(context, layers, details.states),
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
    SpectrumPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    final over = part.isActive, off = part.isDisabled;
    return SpectrumPressable(
      minSize: Size.zero,
      child: part.surface(
        SpectrumFace(
          fill: open
              ? off
                    ? c.gray[100]
                    : over
                    ? c.heading
                    : c.body
              : c.gray[part.isPressed ? 200 : 100].withValues(
                  alpha: part.isActive ? null : 0,
                ),
          radius: part.corners.control,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: Text(
              written,
              maxLines: 1,
              style: part.text(
                figures,
                part.ink(
                  off
                      ? c.disabled
                      : open
                      ? c.gray[25]
                      : over
                      ? c.body
                      : c.subdued,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(SpectrumPart part, RawPageStep step, double size) =>
      SpectrumPressable(
        minSize: Size.zero,
        child: part.surface(
          SpectrumFace(
            fill: part.colors.gray[100].withValues(
              alpha: part.isActive ? null : 0,
            ),
            radius: part.corners.control,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: SpectrumIcon(
                step == RawPageStep.next
                    ? SpectrumIcons.chevronRight
                    : SpectrumIcons.chevronLeft,
                size: part.line,
                color: part.iconInk(
                  part.isDisabled
                      ? part.colors.disabled
                      : part.isActive
                      ? part.colors.body
                      : part.colors.subdued,
                ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Which of a few pages is open, as a row of dots: the open one is longer.
///
/// ```dart
/// SpectrumPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumPageDots extends StatelessWidget {
  /// [pageCount] dots with that of [page] longer.
  const SpectrumPageDots({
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

  /// Its look over [SpectrumThemeData.pageDotsStyle]: the dots' face.
  final SpectrumStyle? style;

  static const double _size = 8;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).pageDotsStyle];
    final change = onPageChanged;
    final reach = change == null
        ? const Size(18, 24)
        : RawTapTargets.of(context).sizeOn();
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    // The room between two dots is part of them, so that a finger finds them;
    // it is the same between any two.
    final beside = (math.max(18, reach.width) - _size) / 2;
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
                mouseCursor: SpectrumPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<SpectrumStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = SpectrumPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: open ? c.body : c.gray[part.isActive ? 600 : 500],
          radius: _size / 2,
        ),
      ),
      child: AnimatedContainer(
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 300)
            : Duration.zero,
        curve: spectrumEase,
        width: _size,
        height: _size,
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
