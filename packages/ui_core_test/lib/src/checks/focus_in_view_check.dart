part of '../checks.dart';

/// Whether Tab brings the control it goes to into view, on a page the reader
/// has scrolled away from the focus.
///
/// Flutter scrolls only the way the key goes. After a turn of the wheel, Tab
/// takes the focus to a control above the view and leaves it there, out of
/// sight, where a web page scrolls to it. A part with a traversal group of its
/// own can do the same on a page that is right otherwise.
///
/// The check goes through the page with Tab, then back with Shift and Tab,
/// from the first control to the last. Before each press it scrolls the page
/// to the end farther from the focus. It names each control the focus then
/// stands on out of view: `Tab to a button "Row 3" leaves it out of view (0 of
/// its 40 px show)`. It goes through once more without scrolling, and names a
/// page that moves although the next control was in sight: `Tab to a button
/// "Row 3" scrolls the page 48 px, though it was in sight`.
///
/// It reads layout boxes, and no pixels. The page is the first scroll view on
/// the screen that scrolls up and down, and its controls must be built when
/// they are out of view (a `SingleChildScrollView` round a `Column`): a
/// `ListView` drops the ones it has scrolled past. A test pumps the page,
/// then:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignFocusInViewCheck()),
///   hasNoDesignProblems,
/// );
/// ```
///
/// ui_core's `rawFocusInView` is the callback that scrolls either way.
@immutable
class DesignFocusInViewCheck implements DesignCheck {
  /// A check of the page on the screen.
  const DesignFocusInViewCheck({
    this.label = '',
    this.tolerance = 1,
    this.most = 100,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// How far, in logical pixels, a control may be cut.
  final double tolerance;

  /// The most presses it makes each way.
  final int most;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final context = _testedContext(tester, at) as Element;
    final page = _pageOf(context);
    if (page == null) {
      return DesignReport(label, const [
        'nothing on the screen scrolls up and down, so there is nowhere to '
            'scroll away to',
      ]);
    }
    final position = page.position;
    final view = page.context.findRenderObject();
    final found = <String>{};
    var pressed = 0;
    for (final (back, away) in const [
      (false, true),
      (true, true),
      (false, false),
      (true, false),
    ]) {
      final key = back ? 'Shift and Tab' : 'Tab';
      // The page's own scope is where Tab begins. Taken from it too, the focus
      // could go above the app, where no key is heard.
      final focused = FocusManager.instance.primaryFocus;
      if (focused is! FocusScopeNode) focused?.unfocus();
      position.jumpTo(
        back ? position.maxScrollExtent : position.minScrollExtent,
      );
      await _settle(tester, 2);
      final met = <FocusNode>{};
      for (var i = 0; i < most; i++) {
        final from = FocusManager.instance.primaryFocus;
        final middle =
            (position.minScrollExtent + position.maxScrollExtent) / 2;
        if (away && i > 0) {
          // From beside the page (a rail), Tab goes to its first control and
          // Shift and Tab to its last: the page is at the other end.
          final toEnd = view != null && _holds(view, from)
              ? position.pixels < middle
              : !back;
          position.jumpTo(
            toEnd ? position.maxScrollExtent : position.minScrollExtent,
          );
          await _settle(tester, 2);
        }
        final before = position.pixels;
        await _tab(tester, back: back);
        await _settle(tester, 4);
        final to = FocusManager.instance.primaryFocus;
        if (to == null || identical(to, from) || !met.add(to)) break;
        final box = to.context?.findRenderObject();
        // Beside the page (a rail, a bar), or a scope with nothing in it.
        if (to is FocusScopeNode ||
            box is! RenderBox ||
            view is! RenderBox ||
            !_holds(view, to)) {
          continue;
        }
        pressed++;
        final name = _nameOf(_controlRound(box));
        final size = box.size;
        final shown = _uncut(box, Offset.zero & size);
        final room = _global(view);
        final want = math.min(size.height, room.height);
        if (shown.height < want - tolerance) {
          found.add(
            '$key to $name leaves it out of view (${_px(shown.height)} of its '
            '${_px(size.height)} px show)',
          );
        }
        final moved = position.pixels - before;
        if (away || moved.abs() <= tolerance) continue;
        final stood = _global(box).shift(Offset(0, moved));
        if (stood.top >= room.top - tolerance &&
            stood.bottom <= room.bottom + tolerance) {
          found.add(
            '$key to $name scrolls the page ${_px(moved.abs())} px, though it '
            'was in sight',
          );
        }
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 2);
    if (pressed == 0) {
      return DesignReport(label, const ['Tab reaches no control on the page']);
    }
    return DesignReport(label, found.toList());
  }

  static bool _holds(RenderObject view, FocusNode? node) =>
      switch (node?.context?.findRenderObject()) {
        final RenderObject box => _isWithin(box, view),
        null => false,
      };

  static Future<void> _tab(WidgetTester tester, {required bool back}) async {
    if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  }

  // The first scroll view on the screen with somewhere to scroll, up and
  // down.
  static ScrollableState? _pageOf(Element context) {
    ScrollableState? found;
    void visit(Element e) {
      if (found != null) return;
      if (e is StatefulElement && e.state is ScrollableState) {
        final state = e.state as ScrollableState;
        final position = state.position;
        final box = e.renderObject;
        if (position.axis == Axis.vertical &&
            position.hasContentDimensions &&
            position.maxScrollExtent > position.minScrollExtent &&
            box != null &&
            _isShown(box)) {
          found = state;
          return;
        }
      }
      e.visitChildren(visit);
    }

    visit(context);
    return found;
  }
}
