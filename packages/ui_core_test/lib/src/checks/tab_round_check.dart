part of '../checks.dart';

/// Finds a page on which Tab doesn't come round to the first control, because
/// it is caught on the way, or on which Tab focuses a control that is out of
/// view.
///
/// It presses Tab until a control has the focus for the second time.
/// [DesignFocusInViewCheck] also scrolls the page away before each press.
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignTabRoundCheck()),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignTabRoundCheck implements DesignCheck {
  /// Creates the check.
  const DesignTabRoundCheck({
    this.label = '',
    this.tolerance = 1,
    this.most = 300,
  });

  /// The name of what is checked, for the messages.
  final String label;

  /// How much of a focused control can be out of view, in logical pixels.
  final double tolerance;

  /// How often it presses Tab at most. A page with more controls fails.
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
