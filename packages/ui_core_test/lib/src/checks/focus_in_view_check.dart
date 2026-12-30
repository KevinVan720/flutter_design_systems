part of '../checks.dart';

/// Finds controls that Tab focuses without scrolling them into view, after the
/// user has scrolled away. ui_core's `rawFocusInView` mends this.
///
/// It presses Tab through the page and back, and scrolls away before each
/// press. It also reports a page that scrolls although the next control was in
/// view.
///
/// It checks only the first vertical scroll view on the screen, and needs
/// controls that are built while they are out of view: use a
/// `SingleChildScrollView`, not a `ListView`.
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignFocusInViewCheck()),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignFocusInViewCheck implements DesignCheck {
  /// Creates the check.
  const DesignFocusInViewCheck({
    this.label = '',
    this.tolerance = 1,
    this.most = 100,
  });

  /// The name of what is checked, for the messages.
  final String label;

  /// How much of a control's height can be out of view, in logical pixels.
  final double tolerance;

  /// How often it presses Tab at most, in each direction.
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
