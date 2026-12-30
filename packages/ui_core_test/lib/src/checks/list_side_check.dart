part of '../checks.dart';

/// Finds lists that open above their field or button although there is enough
/// space below.
///
/// It checks only the lists of a [RawPopover] or a `RawAutocomplete` that ask
/// to open below. Of a long list, only [least] must fit there, or the
/// [RawPopoverPlacement.preferredExtent]. One with [RawPopoverFit.whole] must
/// fit as a whole.
///
/// Open a list, then:
///
/// ```dart
/// const DesignListSideCheck(label: 'Mine')
///     .check(tester.element(find.byType(TaskForm)))
///     .verify();
/// ```
@immutable
class DesignListSideCheck implements DesignCheck {
  /// Creates the check.
  const DesignListSideCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// How much of a long list must fit below its field, in logical pixels. A
  /// [RawPopover] uses its [RawPopoverPlacement.preferredExtent] instead.
  static const double least = 200;

  /// Checks the open lists of the fields and buttons under [context].
  DesignReport check(BuildContext context) {
    final problems = <String>[];
    void find(Element e) {
      // The least of it the room below must hold, when it asks for below.
      final least = switch (e.widget) {
        RawPopover(:final placement)
            when placement.side == RawPopoverSide.below =>
          placement.fit == RawPopoverFit.whole
              ? double.infinity
              : placement.preferredExtent,
        RawAutocomplete<Object>(:final optionsViewOpenDirection)
            when optionsViewOpenDirection != OptionsViewOpenDirection.up =>
          DesignListSideCheck.least,
        _ => null,
      };
      if (least != null) {
        if (_listAbove(e, least) case final problem?) problems.add(problem);
      }
      e.visitChildren(find);
    }

    find(context as Element);
    return DesignReport(label, problems);
  }
}

// What is wrong with the list [anchor] opens, if it is open: null when it
// is closed, below its anchor, or above with too little room below for it
// or [least] of it.
String? _listAbove(Element anchor, double least) {
  final box = anchor.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize || !_isShown(box)) {
    return null;
  }
  final root = _overlayChildOf(anchor, box);
  if (root == null || !root.hasSize) return null;
  final list = _listIn(root);
  if (list == null) return null;
  final field = _global(box);
  final drawn = _global(list);
  if (drawn.bottom > field.top + 0.5) return null;
  final media = MediaQuery.maybeOf(anchor);
  if (media == null) return null;
  final screen = (media.padding + media.viewInsets).deflateRect(
    Offset.zero & media.size,
  );
  final below = screen.bottom - field.bottom;
  final needs = math.min(drawn.height, least);
  if (below < needs + 1) return null;
  final name = _nameOf(box);
  return 'a list over $name at ${_px(drawn.left)}, ${_px(drawn.top)} '
      'opens above it with ${_px(below)} px free below, room for '
      '${drawn.height <= least ? 'its' : '${_px(needs)} px of its'} '
      '${_px(drawn.height)} px: it opens below while below holds it';
}

// The box of what [anchor] shows in an overlay: the first box built under
// it that is laid out outside its own box [own].
RenderBox? _overlayChildOf(Element anchor, RenderBox own) {
  RenderBox? found;
  bool inside(RenderObject r) {
    for (RenderObject? up = r; up != null; up = up.parent) {
      if (identical(up, own)) return true;
    }
    return false;
  }

  void visit(Element e) {
    if (found != null) return;
    final r = e.renderObject;
    if (r is RenderBox && r.attached && !inside(r)) {
      found = r;
      return;
    }
    e.visitChildren(visit);
  }

  anchor.visitChildren(visit);
  return found;
}

// The list's own box under an overlay's [root]: the first box, breadth
// first, that is shorter than the room the overlay gives it and is shown,
// then down the boxes it holds one at a time to the one that holds the
// rows (a room the list may not fill holds the list's own box).
RenderBox? _listIn(RenderBox root) {
  final queue = <RenderObject>[root];
  final room = root.size.height;
  RenderBox? found;
  while (queue.isNotEmpty && found == null) {
    final n = queue.removeAt(0);
    if (n is RenderBox &&
        n.hasSize &&
        n.size.height > 0 &&
        n.size.height < room - 0.5 &&
        _isShown(n)) {
      found = n;
    } else {
      n.visitChildren(queue.add);
    }
  }
  var list = found;
  while (list != null && list is! RenderAbstractViewport) {
    final children = <RenderObject>[];
    list.visitChildren(children.add);
    final only = children.length == 1 ? children.single : null;
    if (only is! RenderBox || !only.hasSize || only.size.height <= 0) break;
    list = only;
  }
  return list;
}
