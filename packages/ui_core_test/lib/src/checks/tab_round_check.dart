part of '../checks.dart';

/// Whether Tab goes through all of a page and comes round to where it began,
/// with whatever has the focus in view.
///
/// Who has no mouse is caught where Tab goes on no further: at a control that
/// takes the focus back, or in a part that sends it round itself. The check
/// presses Tab until the focus stands on a control it has met before. That has
/// to be the first one. Where it is a later one it says so: `Tab comes back to a
/// button "Send the list" and not to a button "Filters", where it began`.
///
/// One cause is easy to miss: a part that wraps what is in it in another widget
/// while it has the focus. What is in it is then built anew as Tab goes on into
/// it, and the focus falls back to the part.
///
/// It also names a control that has the focus out of view, in a list or a page
/// that didn't scroll to it: `Tab to a button "Row 3" leaves it out of view (0
/// × 0 of its 200 × 40 px show)`.
///
/// It reads layout boxes, and no pixels. A test pumps the page, then:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignTabRoundCheck()),
///   hasNoDesignProblems,
/// );
/// ```
///
/// [DesignFocusInViewCheck] scrolls the page away from the focus before each
/// press, which this one doesn't.
@immutable
class DesignTabRoundCheck implements DesignCheck {
  /// A check of the page on the screen.
  const DesignTabRoundCheck({
    this.label = '',
    this.tolerance = 1,
    this.most = 300,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// How far, in logical pixels, a control that has the focus may be cut.
  final double tolerance;

  /// The most presses it makes. A page with more controls in one round is told
  /// as one Tab never comes round.
  final int most;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final window = _global(
      _testedContext(tester, at).findRenderObject()! as RenderBox,
    );
    final focused = FocusManager.instance.primaryFocus;
    if (focused is! FocusScopeNode) focused?.unfocus();
    await _settle(tester, 2);
    final found = <String>{};
    final met = <FocusNode>[];
    final names = <String>[];
    var round = false;
    while (!round && met.length < most) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester, 6);
      final to = FocusManager.instance.primaryFocus;
      final box = to?.context?.findRenderObject();
      if (to == null || to is FocusScopeNode || box is! RenderBox) {
        found.add(
          met.isEmpty
              ? 'Tab reaches no control on the page'
              : 'Tab from ${names.last} leaves the focus nowhere',
        );
        break;
      }
      final again = met.indexOf(to);
      if (again >= 0) {
        round = true;
        // What was built only while the page stood elsewhere can't come again.
        final first = met.indexWhere((node) => node.context?.mounted ?? false);
        if (again > first) {
          found.add(
            'Tab comes back to ${names[again]} and not to ${names[first]}, '
            'where it began: it is caught in '
            '${met.length - again == 1 ? 'one control' : '${met.length - again} controls'}',
          );
        }
        continue;
      }
      met.add(to);
      final name = _nameOf(_controlRound(box));
      names.add(name);
      final size = _global(box);
      final shown = _uncut(box, Offset.zero & box.size).intersect(window);
      final wide = math.max(0.0, shown.width);
      final high = math.max(0.0, shown.height);
      // A control larger than the window shows as much as the window has room.
      if (wide < math.min(size.width, window.width) - tolerance ||
          high < math.min(size.height, window.height) - tolerance) {
        found.add(
          'Tab to $name leaves it out of view (${_px(wide)} × ${_px(high)} of '
          'its ${_px(size.width)} × ${_px(size.height)} px show)',
        );
      }
    }
    if (!round && met.length >= most) {
      found.add('Tab has not come round after $most presses');
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 2);
    return DesignReport(label, found.toList());
  }
}
