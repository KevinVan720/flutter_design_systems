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
/// NothingPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class NothingPagination extends StatelessWidget {
  /// [pageCount] pages with [page] open.
  const NothingPagination({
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.paginationStyle]: the faces and
  /// the figures.
  final NothingStyle? style;

  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, NothingTheme.of(context).paginationStyle];
    final part = NothingPart(context, layers, const {});
    final figures = part.type.label.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The last page's number is the widest: all figures have one width.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = part.height;
    final wide = math.max(height, widest.width + 18);
    final tall = math.max(height, widest.height + 8);
    widest.dispose();
    return NothingTight(
      child: LayoutBuilder(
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
              NothingPart(context, layers, details.states),
              figures,
              words.formatDecimal(item.first + 1),
              open: details.current,
              size: Size(wide, tall),
            );
          },
          stepBuilder: (context, details) => _arrow(
            NothingPart(context, layers, details.states),
            details.step,
            tall,
          ),
          layoutBuilder: (context, parts) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [?parts.previous, ...parts.items, ?parts.next],
          ),
        ),
      ),
    );
  }

  Widget _number(
    NothingPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    return NothingPressable(
      minSize: Size.zero,
      child: part.surface(
        NothingFace(
          fill: open ? part.overSolid(c.main) : part.veil,
          radius: part.corners.control,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: NothingTurn(
              part: part,
              on: open,
              builder: (context, part, on) => Text(
                written,
                maxLines: 1,
                style: part.text(
                  figures,
                  part.ink(
                    on
                        ? c.onMain
                        : part.isOver
                        ? c.ink
                        : part.quietInk,
                    solid: on,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(NothingPart part, RawPageStep step, double size) =>
      NothingPressable(
        minSize: Size.zero,
        child: part.surface(
          NothingFace(fill: part.veil, radius: part.corners.control),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: NothingIcon(
                step == RawPageStep.next
                    ? NothingIcons.chevronEnd
                    : NothingIcons.chevronStart,
                size: 20,
                color: part.iconInk(
                  part.isOver ? part.colors.ink : part.colors.inkMuted,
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Which of a few pages is open, as a row of dots: the open one is longer.
///
/// ```dart
/// NothingPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class NothingPageDots extends StatelessWidget {
  /// [pageCount] dots with that of [page] longer.
  const NothingPageDots({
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

  /// Its look over [NothingThemeData.pageDotsStyle]: the dots' face.
  final NothingStyle? style;

  static const double _size = 7, _open = 18;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).pageDotsStyle];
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
                mouseCursor: NothingPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<NothingStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = NothingPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return NothingSurface(
      face: part.face(
        NothingFace(
          fill: open
              ? c.ink
              : part.isOver
              ? Color.lerp(c.inkMuted, c.ink, 0.4)!
              : c.isDark
              ? c.inkFaint
              : Color.lerp(c.inkFaint, c.inkMuted, 0.7)!,
          radius: 4,
        ),
        rim: false,
      ),
      child: AnimatedContainer(
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 300)
            : Duration.zero,
        curve: nothingEase,
        width: open ? _open : _size,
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
