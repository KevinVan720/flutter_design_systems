import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The page numbers of a long list, with an arrow at each end. Where they don't
/// all fit, some are left out.
///
/// ```dart
/// AuroraPagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class AuroraPagination extends StatelessWidget {
  /// The numbers of [pageCount] pages, of which [page] is open.
  const AuroraPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The open page, from 0.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to open; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.paginationStyle]: the light, the
  /// background and the numbers.
  final AuroraStyle? style;

  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, AuroraTheme.of(context).paginationStyle];
    final part = AuroraPart(context, layers, const {});
    final figures = part.theme.textTheme.label.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // The last page's number is the widest: all figures have one width.
    final widest = TextPainter(
      text: TextSpan(text: words.formatDecimal(pageCount), style: figures),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = part.isTouch ? 44.0 : 34.0;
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
            AuroraPart(context, layers, details.states),
            figures,
            words.formatDecimal(item.first + 1),
            open: details.current,
            size: Size(wide, tall),
          );
        },
        stepBuilder: (context, details) => _arrow(
          AuroraPart(context, layers, details.states),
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
    AuroraPart part,
    TextStyle figures,
    String written, {
    required bool open,
    required Size size,
  }) {
    final c = part.colors;
    final over = part.isOver;
    return AuroraPressable(
      minSize: Size.zero,
      child: part.surface(
        AuroraFace(
          fill: open && part.isPlain
              ? c.chosen
              : over
              ? part.raisedOver
              : c.raised,
          hairline: open ? 0.10 : 0.055,
          radius: 11,
          opacity: open || over ? 1 : 0,
          flare: open && !part.isPlain
              ? const AuroraFlare(strength: 0.8, width: 0.9, height: 15)
              : null,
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

  Widget _arrow(AuroraPart part, RawPageStep step, double size) =>
      AuroraPressable(
        minSize: Size.zero,
        child: part.surface(
          AuroraFace(
            fill: part.raisedOver,
            radius: 11,
            opacity: part.isOver ? 1 : 0,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: AuroraIcon(
                step == RawPageStep.next
                    ? AuroraIcons.chevronEnd
                    : AuroraIcons.chevronStart,
                size: 17,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];

/// Dots that show which of a few pages is open.
///
/// ```dart
/// AuroraPageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => pages.jumpToPage(next),
/// )
/// ```
///
/// {@category Navigation}
class AuroraPageDots extends StatelessWidget {
  /// The dots of [pageCount] pages, of which [page] is open.
  const AuroraPageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  });

  /// How many pages there are.
  final int pageCount;

  /// The open page, from 0.
  final int page;

  /// Called with the page of the dot that is pressed; null: they can't be
  /// pressed.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader reads for a dot, from its page and the number of
  /// pages.
  final String Function(int index, int count)? pageLabel;

  /// Its style, over [AuroraThemeData.pageDotsStyle]: the light, the colour of
  /// the dots and the mouse cursor.
  final AuroraStyle? style;

  static const double _size = 8, _open = 24;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).pageDotsStyle];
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
                mouseCursor: AuroraPart.cursor(layers),
                builder: (context, states, _) => cell(index, states),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<AuroraStyle?> layers,
    Set<WidgetState> states, {
    required bool open,
  }) {
    final part = AuroraPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return AuroraSurface(
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: open
              ? (part.isPlain ? c.ink : c.lit)
              : part.isOver
              ? c.inkMuted
              : c.isDark
              ? Color.lerp(c.chosenOver, c.value, 0.5)!
              : c.knob,
          hairline: open && !part.isPlain ? 0.2 : 0,
          radius: 4,
          reach: 0,
          flare: open && !part.isPlain
              ? const AuroraFlare(width: 1, height: 8, white: 0.5)
              : null,
        ),
        rim: false,
      ),
      child: AnimatedContainer(
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 230)
            : Duration.zero,
        curve: Curves.easeOutCubic,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
