import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

/// The pages of a long list, with an arrow at each end: the open one is lit
/// from below.
///
/// Where the row has no room it leaves out pages, the ones far from the open
/// one first.
///
/// ```dart
/// BacklitPagination(
///   page: page,
///   count: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class BacklitPagination extends StatelessWidget {
  /// [count] pages with [page] open.
  const BacklitPagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The open page; the first is 0.
  final int page;

  /// How many pages there are.
  final int count;

  /// Called with the page to open; null turns the row off.
  final ValueChanged<int>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.paginationStyle]: the light, the faces and
  /// the figures.
  final BacklitStyle? style;

  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, BacklitTheme.of(context).paginationStyle];
    final part = BacklitPart(context, layers, const {});
    final figures = part.theme.textTheme.label.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The last page's number is the widest, as the figures are all as wide.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(count), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = part.isTouch ? 44.0 : 38.0;
    final wide = math.max(height, widest.width + 18);
    final tall = math.max(height, widest.height + 8);
    widest.dispose();
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: count,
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
            BacklitPart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
          );
        },
        stepBuilder: (context, details) => _arrow(
          BacklitPart(context, layers, details.states),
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
    BacklitPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    final over = part.isOver;
    return BacklitPressable(
      minSize: Size.zero,
      child: part.surface(
        BacklitFace(
          fill: part.raised,
          radius: 22,
          gap: 6,
          opacity: open || over || part.isFocused ? 1 : 0,
          lamp: open && !part.isPlain ? backlitChosenLamp : null,
          edge: open && part.isPlain ? c.ink : null,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: Text(
              written,
              maxLines: 1,
              style: part.text(
                figures,
                part.ink(open || over ? c.ink : c.inkMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(BacklitPart part, RawPageStep step, double size) =>
      BacklitPressable(
        minSize: Size.zero,
        child: part.surface(
          BacklitFace(
            fill: part.raised,
            radius: 22,
            gap: 6,
            opacity: part.isOver || part.isFocused ? 1 : 0,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: BacklitIcon(
                step == RawPageStep.next
                    ? BacklitIcons.chevronEnd
                    : BacklitIcons.chevronStart,
                size: 17,
                applyTextScaling: false,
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
      final items = window.itemsFor(page, count);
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
      ..add(IntProperty('count', count))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Which of a few pages is open, as a row of dots: the open one is longer and
/// lit.
///
/// ```dart
/// BacklitPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class BacklitPageDots extends StatelessWidget {
  /// [pageCount] dots with that of [page] lit.
  const BacklitPageDots({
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

  /// Its look over [BacklitThemeData.pageDotsStyle]: the light and the dots'
  /// face.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).pageDotsStyle];
    final change = onPageChanged;
    final reach = change == null
        ? const Size(18, 24)
        : RawTapTargets.of(context).sizeOn();
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    Widget cell(int index, Set<WidgetState> states) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: reach.height),
      child: Padding(
        // The room between two dots is part of them, so that a finger finds
        // them, and the same round the long one.
        padding: EdgeInsets.symmetric(horizontal: (reach.width - 8) / 2),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: _dot(context, layers, states, open: index == page),
        ),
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
                mouseCursor: BacklitPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<BacklitStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = BacklitPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return BacklitSurface(
      effects: part.effects,
      face: part.face(
        BacklitFace.opening(
          fill: part.isOver && !open ? c.raisedOver : c.open,
          radius: 5,
          touch: 0,
          rim: c.rim,
          level: open ? 1 : 0,
        ),
      ),
      child: AnimatedContainer(
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 230)
            : Duration.zero,
        curve: Curves.easeOutCubic,
        width: open ? 28 : 10,
        height: 10,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
