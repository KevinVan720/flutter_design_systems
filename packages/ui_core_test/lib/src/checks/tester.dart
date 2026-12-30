part of '../checks.dart';

/// A check that a widget test runs with [DesignChecks.runDesignCheck]:
///
/// ```dart
/// final report = await tester.runDesignCheck(const DesignTapTargetCheck());
/// expect(report, hasNoDesignProblems);
/// ```
abstract interface class DesignCheck {
  /// Checks what is under [at]; null checks the screen of the first view.
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at});
}

/// Runs a [DesignCheck] in a widget test.
extension DesignChecks on WidgetTester {
  /// Runs [check] on what is under [at]; null checks the screen of every view.
  ///
  /// ```dart
  /// final report = await tester.runDesignCheck(
  ///   const DesignContrastCheck(),
  ///   at: find.byType(SettingsScreen),
  /// );
  /// ```
  Future<DesignReport> runDesignCheck(DesignCheck check, {Finder? at}) async {
    final screens = at == null ? _screensOf(this) : const <Element>[];
    if (screens.length < 2) return check.checkOn(this, at: at);
    final reports = [
      for (final screen in screens)
        await check.checkOn(
          this,
          at: find.byElementPredicate((element) => identical(element, screen)),
        ),
    ];
    return DesignReport(
      reports.first.label,
      [for (final report in reports) ...report.problems],
      advisories: [for (final report in reports) ...report.advisories],
    );
  }
}

/// Matches a [DesignReport] without problems. Its advisories don't matter.
///
/// ```dart
/// expect(await tester.runDesignCheck(const DesignOverflowCheck()), hasNoDesignProblems);
/// ```
const Matcher hasNoDesignProblems = _HasNoDesignProblems();

class _HasNoDesignProblems extends Matcher {
  const _HasNoDesignProblems();

  @override
  bool matches(Object? item, Map<Object?, Object?> matchState) =>
      item is DesignReport && item.problems.isEmpty;

  @override
  Description describe(Description description) =>
      description.add('a design report with no problems');

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map<Object?, Object?> matchState,
    bool verbose,
  ) {
    if (item is! DesignReport) {
      return mismatchDescription.add('is not a DesignReport');
    }
    return mismatchDescription.add(_problemsOf(item));
  }
}

String _problemsOf(DesignReport report) =>
    '${_heading(report.label, report.problems.length)}\n'
    '${report.problems.join('\n')}';

// A report's first line: its label, if it has one, and how many problems it
// lists.
String _heading(String label, int count) =>
    '${label.isEmpty ? '' : '$label: '}$count problem(s)';

// The context a check run on [tester] reads: [at]'s element, or the screen
// of the first view.
BuildContext _testedContext(WidgetTester tester, Finder? at) => at == null
    ? _screensOf(tester).firstOrNull ?? tester.binding.rootElement!
    : tester.element(at);

// The topmost widget of each of [tester]'s views: the one whose box the view
// holds, below the view's own widgets, so a check reads its media query.
List<Element> _screensOf(WidgetTester tester) {
  final found = <Element>[];
  final roots = <RenderObject>{};
  for (final element in collectAllElementsFrom(
    tester.binding.rootElement!,
    skipOffstage: false,
  )) {
    final box = element.renderObject;
    if (box is RenderBox && box.parent is RenderView && roots.add(box)) {
      found.add(element);
    }
  }
  return found;
}
