import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Tab's way over a page whose bar stands in its scroll view: the bar first,
/// then what the page holds, from top to bottom.
///
/// A page scrolls away under its bar, and what has gone stands higher than the
/// bar's buttons then. In the plain reading order it would come before them,
/// and Shift+Tab would go from the bar back into the page. [NothingHost] gives
/// this order to every page in it.
///
/// A [FocusTraversalGroup] of an app's own has an order of its own; give it
/// this one where it goes round a page with a [NothingSliverAppBar]:
///
/// ```dart
/// FocusTraversalGroup(
///   policy: NothingTraversalPolicy(),
///   child: page,
/// )
/// ```
///
/// {@category Navigation}
class NothingTraversalPolicy extends ReadingOrderTraversalPolicy {
  /// The order; [requestFocusCallback] brings what takes the focus into view.
  NothingTraversalPolicy({super.requestFocusCallback = rawFocusInView});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final sorted = super.sortDescendants(descendants, currentNode).toList();
    final bars = <ScrollableState, List<FocusNode>>{};
    for (final node in sorted) {
      if (_barRound(node) case final page?) {
        (bars[page] ??= []).add(node);
      }
    }
    if (bars.isEmpty) return sorted;
    final pages = <ScrollableState, List<FocusNode>>{};
    final pageOf = <FocusNode, ScrollableState>{};
    for (final node in sorted) {
      if (_pageRound(node, bars) case final page?) {
        pageOf[node] = page;
        if (!bars[page]!.contains(node)) (pages[page] ??= []).add(node);
      }
    }
    return [
      for (final node in sorted)
        if (pageOf[node] case final page?) ...[
          // The page stands where its bar does.
          if (node == bars[page]!.first) ...[...bars[page]!, ...?pages[page]],
        ] else
          node,
    ];
  }

  // The scroll view whose bar [node] is in.
  static ScrollableState? _barRound(FocusNode node) => node.context
      ?.getElementForInheritedWidgetOfExactType<NothingPinned>()
      ?.findAncestorStateOfType<ScrollableState>();

  // Which of [bars]' scroll views holds [node].
  static ScrollableState? _pageRound(
    FocusNode node,
    Map<ScrollableState, List<FocusNode>> bars,
  ) {
    ScrollableState? page;
    node.context?.visitAncestorElements((above) {
      if (above case StatefulElement(:final ScrollableState state)
          when bars.containsKey(state)) {
        page = state;
      }
      return page == null;
    });
    return page;
  }
}

/// Round a bar that stays at the top of its scroll view. Not exported.
class NothingPinned extends InheritedWidget {
  /// Marks [child].
  const NothingPinned({super.key, required super.child});

  @override
  bool updateShouldNotify(NothingPinned oldWidget) => false;
}
