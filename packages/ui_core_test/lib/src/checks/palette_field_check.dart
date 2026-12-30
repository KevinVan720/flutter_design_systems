part of '../checks.dart';

/// Finds a command palette whose text field moves while the user types, because
/// its list gets shorter.
///
/// It types each of [queries] into the first text field of the open palette,
/// then clears it. `showRawCommandPalette` keeps the field in its place, and so
/// does `RawSteadyAlign` in a route of your own. Open the palette, then:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(
///     const DesignPaletteFieldCheck(queries: ['pro', 'zzzz']),
///   ),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignPaletteFieldCheck implements DesignCheck {
  /// Creates the check.
  const DesignPaletteFieldCheck({
    this.label = '',
    required this.queries,
    this.tolerance = 0.5,
  });

  /// The name of what is checked, for the messages.
  final String label;

  /// What it types, one after the other. Give it a text that leaves a few
  /// commands, and one that leaves none.
  final List<String> queries;

  /// How far the field can move, in logical pixels.
  final double tolerance;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final context = _testedContext(tester, at) as Element;
    final overlays = DesignKeyboardCheck._overlaysWithFields(context);
    if (overlays.isEmpty) {
      return DesignReport(label, const ['no open overlay holds a text field']);
    }
    final (_, name, fields) = overlays.last;
    final field = fields.first;
    final found = <String>[];
    double top() => _global(field.renderEditable).top;
    final opened = top();
    for (final query in [...queries, '']) {
      await tester.enterText(
        find.byElementPredicate(
          (element) => identical(element, field.context),
          skipOffstage: false,
        ),
        query,
      );
      await _settle(tester, 12);
      if (!field.mounted) {
        found.add(
          'in $name: the text field is built anew as "$query" is typed',
        );
        break;
      }
      final moved = top() - opened;
      if (moved.abs() <= tolerance) continue;
      found.add(
        'in $name: the text field moves ${_px(moved.abs())} px '
        '${moved > 0 ? 'down' : 'up'} as '
        '${query.isEmpty ? 'it is cleared' : '"$query" is typed'}',
      );
    }
    return DesignReport(label, found);
  }
}
