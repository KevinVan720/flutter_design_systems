part of '../checks.dart';

/// Whether the field of an open command palette (or of any overlay with a
/// field over a list it filters) stays where it is while the reader types.
///
/// A palette placed by its middle moves as its list gets shorter, and the
/// line being typed goes with it. The check types each of [queries] in the
/// open overlay's first text field and reads its top each time: `in a popup
/// "Commands": the text field moves 52 px down as "zzzz" is typed`. Give it a
/// word that leaves a few commands and one that leaves none. Then it clears
/// the field, and reads its top once more.
///
/// It reads layout boxes, and no pixels. A test opens the palette, lets it
/// settle, then:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(
///     const DesignPaletteFieldCheck(queries: ['pro', 'zzzz']),
///   ),
///   hasNoDesignProblems,
/// );
/// ```
///
/// ui_core's `showRawCommandPalette` keeps the field's place, and its
/// `RawSteadyAlign` does so in a route of a design's own.
@immutable
class DesignPaletteFieldCheck implements DesignCheck {
  /// A check that types [queries].
  const DesignPaletteFieldCheck({
    this.label = '',
    required this.queries,
    this.tolerance = 0.5,
  });

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// What it types, one after the other: words that leave fewer commands,
  /// and one that leaves none.
  final List<String> queries;

  /// How far, in logical pixels, the field may move.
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
