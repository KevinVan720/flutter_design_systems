/// Buttons for the pages of a list.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'pressable.dart';

/// One place in a [RawPagination]: a page, or a gap for pages that don't show.
/// Pages count from 0.
///
/// {@category Navigation & shell}
@immutable
class RawPageItem {
  /// The place of [page].
  const RawPageItem.page(int page) : first = page, last = page, isGap = false;

  /// A gap for the pages from [first] to [last].
  const RawPageItem.gap(this.first, this.last)
    : assert(first <= last, 'a gap hides at least one page'),
      isGap = true;

  /// The page, or the first page in the gap.
  final int first;

  /// The page, or the last page in the gap.
  final int last;

  /// Whether it is a gap.
  final bool isGap;

  /// The page; null for a gap.
  int? get page => isGap ? null : first;

  /// The number of pages in the gap; 0 for a page.
  int get hidden => isGap ? last - first + 1 : 0;

  @override
  bool operator ==(Object other) =>
      other is RawPageItem &&
      other.first == first &&
      other.last == last &&
      other.isGap == isGap;

  @override
  int get hashCode => Object.hash(first, last, isGap);

  @override
  String toString() => isGap ? 'gap $first-$last' : 'page $first';
}

/// Which pages a [RawPageWindow] shows near the first and the last page.
///
/// {@category Navigation & shell}
enum RawPageWindowShape {
  /// Only the pages at the ends, the current page and those beside it. The
  /// number of buttons changes with the page.
  compact,

  /// As [compact], but with more pages while the current one is near an end.
  endRuns,

  /// The same number of places at every page, so that the buttons don't move.
  stable,
}

/// Returns the pages and gaps to show for the current [page] of [count].
///
/// {@category Navigation & shell}
typedef RawPageItemsBuilder = List<RawPageItem> Function(int page, int count);

/// Which pages a [RawPagination] shows: [boundaries] at each end, and
/// [siblings] on both sides of the current page. Gaps stand for the others.
///
/// To choose the pages yourself, use [RawPageWindow.from].
///
/// ```dart
/// const RawPageWindow(shape: RawPageWindowShape.compact).itemsFor(4, 12)
/// ```
///
/// {@category Navigation & shell}
@immutable
class RawPageWindow {
  /// Shows [boundaries] pages at each end, and [siblings] on both sides of the
  /// current page.
  const RawPageWindow({
    this.siblings = 1,
    this.boundaries = 1,
    this.shape = RawPageWindowShape.stable,
    this.fillSingleGaps = true,
  }) : assert(siblings >= 0, 'siblings is not negative'),
       assert(boundaries >= 0, 'boundaries is not negative'),
       _items = null;

  /// Shows the pages and gaps that [items] returns.
  const RawPageWindow.from(RawPageItemsBuilder items)
    : _items = items,
      siblings = 1,
      boundaries = 1,
      shape = RawPageWindowShape.stable,
      fillSingleGaps = true;

  /// How many pages show on each side of the current page.
  final int siblings;

  /// How many pages show at each end.
  final int boundaries;

  /// Which pages show near the first and the last page.
  final RawPageWindowShape shape;

  /// Whether a gap for a single page shows that page.
  final bool fillSingleGaps;

  final RawPageItemsBuilder? _items;

  /// The pages and gaps for the current [page] of [count], in order.
  List<RawPageItem> itemsFor(int page, int count) {
    final own = _items;
    if (own != null) return own(page, count);
    if (count <= 0) return const [];
    final n = count;
    final p = page.clamp(0, n - 1) + 1;
    final s = siblings;
    final b = boundaries;
    final all = shape != RawPageWindowShape.compact && n <= 2 * b + 2 * s + 3;
    // Pages from 1 here, the way the shapes read.
    final shown = List<bool>.filled(n + 2, all);
    void show(int from, int to) {
      for (var i = math.max(from, 1); i <= math.min(to, n); i++) {
        shown[i] = true;
      }
    }

    if (!all) {
      show(1, b);
      show(n - b + 1, n);
      show(p - s, p + s);
      if (shape != RawPageWindowShape.compact) {
        final run = shape == RawPageWindowShape.stable ? 2 * s + 2 : 2 * s + 1;
        if (p <= b + s + 1) show(b + 1, b + run);
        if (p >= n - b - s) show(n - b - run + 1, n - b);
      }
    }
    final out = <RawPageItem>[];
    var i = 1;
    while (i <= n) {
      if (shown[i]) {
        out.add(RawPageItem.page(i - 1));
        i++;
        continue;
      }
      var j = i;
      while (j < n && !shown[j + 1]) {
        j++;
      }
      out.add(
        fillSingleGaps && j == i
            ? RawPageItem.page(i - 1)
            : RawPageItem.gap(i - 1, j - 1),
      );
      i = j + 1;
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is RawPageWindow &&
      other.siblings == siblings &&
      other.boundaries == boundaries &&
      other.shape == shape &&
      other.fillSingleGaps == fillSingleGaps &&
      other._items == _items;

  @override
  int get hashCode =>
      Object.hash(siblings, boundaries, shape, fillSingleGaps, _items);

  @override
  String toString() => _items != null
      ? 'RawPageWindow.from(…)'
      : 'RawPageWindow(siblings: $siblings, boundaries: $boundaries, '
            'shape: ${shape.name}, fillSingleGaps: $fillSingleGaps)';
}

/// What [RawPagination.itemBuilder] gets to draw a page or a gap.
///
/// {@category Navigation & shell}
@immutable
class RawPageItemDetails {
  /// Made by the [RawPagination].
  const RawPageItemDetails({
    required this.item,
    required this.current,
    required this.count,
    required this.states,
  });

  /// The page or the gap.
  final RawPageItem item;

  /// Whether it is the current page.
  final bool current;

  /// The number of pages.
  final int count;

  /// The button's states, with [WidgetState.selected] for the current page. A
  /// gap has only [WidgetState.disabled].
  final Set<WidgetState> states;

  /// Whether it can be used.
  bool get enabled => !states.contains(WidgetState.disabled);
}

/// A button that goes to the page before or after.
///
/// {@category Navigation & shell}
enum RawPageStep {
  /// To the page before.
  previous,

  /// To the page after.
  next,
}

/// What [RawPagination.stepBuilder] gets to draw a button.
///
/// {@category Navigation & shell}
@immutable
class RawPageStepDetails {
  /// Made by the [RawPagination].
  const RawPageStepDetails({
    required this.step,
    required this.target,
    required this.states,
  });

  /// Which of the two buttons it is.
  final RawPageStep step;

  /// The page it goes to; null when there is none.
  final int? target;

  /// The button's states, with [WidgetState.disabled] when there is no page to
  /// go to.
  final Set<WidgetState> states;

  /// Whether it can be used.
  bool get enabled => !states.contains(WidgetState.disabled);
}

/// What [RawPagination.layoutBuilder] gets to lay out.
///
/// {@category Navigation & shell}
@immutable
class RawPaginationParts {
  /// Made by the [RawPagination].
  const RawPaginationParts({
    required this.items,
    required this.places,
    required this.page,
    required this.count,
    this.previous,
    this.next,
  });

  /// The pages and gaps, in order.
  final List<Widget> items;

  /// What each of [items] is, in the same order.
  final List<RawPageItem> places;

  /// The button for the page before; null without a
  /// [RawPagination.stepBuilder].
  final Widget? previous;

  /// The button for the page after; null without a [RawPagination.stepBuilder].
  final Widget? next;

  /// The current page, from 0.
  final int page;

  /// The number of pages.
  final int count;
}

/// Builds the button of a page, or a gap.
///
/// {@category Navigation & shell}
typedef RawPageItemBuilder = Widget Function(
  BuildContext context,
  RawPageItemDetails details,
);

/// Builds the button for the page before or after.
///
/// {@category Navigation & shell}
typedef RawPageStepBuilder = Widget Function(
  BuildContext context,
  RawPageStepDetails details,
);

/// Lays out the buttons of a [RawPagination].
///
/// {@category Navigation & shell}
typedef RawPaginationLayoutBuilder = Widget Function(
  BuildContext context,
  RawPaginationParts parts,
);

/// The name of a page for a screen reader.
///
/// {@category Navigation & shell}
typedef RawPageLabel = String Function(int page);

/// Buttons for the pages of a list, and for the page before and after.
///
/// [window] decides which pages show; gaps stand for the others. [itemBuilder]
/// draws the pages and gaps, and [stepBuilder] the two buttons beside them.
/// Pages count from 0, so show 1 for page 0.
///
/// ```dart
/// RawPagination(
///   page: 2,
///   count: 12,
///   onChanged: (page) {},
///   itemBuilder: (context, details) => SizedBox(
///     width: 32,
///     height: 32,
///     child: Center(
///       child: Text(details.item.isGap ? '…' : '${details.item.first + 1}'),
///     ),
///   ),
///   stepBuilder: (context, details) => SizedBox(
///     width: 32,
///     height: 32,
///     child: Center(
///       child: Text(details.step == RawPageStep.previous ? '‹' : '›'),
///     ),
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawPagination extends StatelessWidget {
  /// Buttons for [count] pages, of which [page] is the current one.
  const RawPagination({
    required this.page,
    required this.count,
    required this.onChanged,
    required this.itemBuilder,
    this.stepBuilder,
    this.layoutBuilder,
    this.window = const RawPageWindow(),
    this.semanticLabel,
    this.semanticPageLabel,
    this.mouseCursor,
    super.key,
  }) : assert(count >= 0, 'count is not negative'),
       assert(
         count == 0 || (page >= 0 && page < count),
         'page is one of the pages',
       );

  /// The current page, from 0.
  final int page;

  /// The number of pages.
  final int count;

  /// Called with the page the user goes to; null disables the buttons.
  final ValueChanged<int>? onChanged;

  /// Builds the button of a page, or a gap.
  final RawPageItemBuilder itemBuilder;

  /// Builds the buttons for the page before and after; null for none.
  final RawPageStepBuilder? stepBuilder;

  /// Lays out the buttons; null uses a row.
  final RawPaginationLayoutBuilder? layoutBuilder;

  /// Which pages show.
  final RawPageWindow window;

  /// The name for a screen reader, which then finds the buttons as navigation;
  /// null doesn't group them.
  final String? semanticLabel;

  /// The name of a page for a screen reader; null uses "3 of 12", in the user's
  /// language.
  final RawPageLabel? semanticPageLabel;

  /// The mouse cursor over a button; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor over buttons that can be used.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final on = change != null;
    final label = semanticPageLabel ?? (p) => words.positionLabel(p + 1, count);
    final places = window.itemsFor(page, count);
    final items = <Widget>[
      for (final item in places)
        if (item.isGap)
          KeyedSubtree(
            key: ValueKey('gap ${item.first}'),
            child: ExcludeSemantics(
              child: itemBuilder(
                context,
                RawPageItemDetails(
                  item: item,
                  current: false,
                  count: count,
                  states: {if (!on) WidgetState.disabled},
                ),
              ),
            ),
          )
        else
          RawButton(
            key: ValueKey('page ${item.first}'),
            selected: item.first == page,
            semanticSelected: item.first == page,
            semanticLabel: label(item.first),
            excludeSemantics: true,
            mouseCursor: mouseCursor,
            // The current page is where you are: a key that takes a press
            // and does nothing with it.
            onPressed: !on
                ? null
                : item.first == page
                ? () {}
                : () => change(item.first),
            builder: (context, states, _) => itemBuilder(
              context,
              RawPageItemDetails(
                item: item,
                current: item.first == page,
                count: count,
                states: states,
              ),
            ),
          ),
    ];
    Widget? step(RawPageStep which) {
      final build = stepBuilder;
      if (build == null) return null;
      final target = which == RawPageStep.previous ? page - 1 : page + 1;
      final reachable = target >= 0 && target < count;
      return RawButton(
        key: ValueKey(which),
        semanticLabel: which == RawPageStep.previous
            ? words.previousPageTooltip
            : words.nextPageTooltip,
        excludeSemantics: true,
        mouseCursor: mouseCursor,
        onPressed: on && reachable ? () => change(target) : null,
        builder: (context, states, _) => build(
          context,
          RawPageStepDetails(
            step: which,
            target: reachable ? target : null,
            states: states,
          ),
        ),
      );
    }

    final parts = RawPaginationParts(
      items: items,
      places: places,
      previous: step(RawPageStep.previous),
      next: step(RawPageStep.next),
      page: page,
      count: count,
    );
    final laid =
        layoutBuilder?.call(context, parts) ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [?parts.previous, ...parts.items, ?parts.next],
        );
    if (semanticLabel == null) return laid;
    return Semantics(
      container: true,
      role: SemanticsRole.navigation,
      label: semanticLabel,
      child: laid,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('count', count))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>(
          'onChanged',
          onChanged,
          ifNull: 'disabled',
        ),
      )
      ..add(
        ObjectFlagProperty<RawPageItemBuilder>.has('itemBuilder', itemBuilder),
      )
      ..add(
        ObjectFlagProperty<RawPageStepBuilder>.has('stepBuilder', stepBuilder),
      )
      ..add(
        ObjectFlagProperty<RawPaginationLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPageWindow>(
          'window',
          window,
          defaultValue: const RawPageWindow(),
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawPageLabel>.has(
          'semanticPageLabel',
          semanticPageLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      );
  }
}
