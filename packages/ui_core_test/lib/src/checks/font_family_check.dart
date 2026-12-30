part of '../checks.dart';

/// Finds text that loses the app's own font, because the design system makes
/// its [TextStyle]s with `package:`.
///
/// An app's font `Inter` then becomes `packages/my_design/Inter`, which doesn't
/// exist. The design system should name its font `packages/my_design/Mine` and
/// leave out `package:`.
///
/// Each of [families] must also be used by some text on the screen. Only names
/// are compared, so the fonts needn't be loaded. Use your fonts wherever an app
/// can set one, then:
///
/// ```dart
/// final report = await tester.runDesignCheck(
///   const DesignFontFamilyCheck(families: ['Inter', 'packages/my_fonts/Lora']),
/// );
/// expect(report, hasNoDesignProblems);
/// ```
@immutable
class DesignFontFamilyCheck implements DesignCheck {
  /// Creates the check.
  const DesignFontFamilyCheck({required this.families, this.label = ''});

  /// The name of what is checked, for the messages.
  final String label;

  /// The font families that the screen uses, as given to its [TextStyle]s:
  /// `Inter`, or `packages/my_fonts/Lora` for one in a package.
  final List<String> families;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks the text under [context].
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final met = <String>{};
    final problems = <String>[];

    void read(InlineSpan text) {
      text.visitChildren((span) {
        final style = span.style;
        for (final name in {
          ?style?.fontFamily,
          ...?style?.fontFamilyFallback,
        }) {
          if (families.contains(name)) {
            met.add(name);
          } else if (families.where((f) => name.endsWith('/$f')).firstOrNull
              case final given?) {
            met.add(given);
            problems.add(
              'the text ${_quoted(span)} is set in $name, not in $given: a '
              "text style under it was made with package:, which stays before "
              "another style's family; name the registered family there and "
              'leave package out',
            );
          }
        }
        return true;
      });
    }

    void visit(RenderObject node) {
      if (node is RenderParagraph) read(node.text);
      if (node is RenderEditable) {
        if (node.text case final typed?) read(typed);
      }
      _visitShown(node, visit);
    }

    visit(root);
    return DesignReport(label, [
      ...problems,
      for (final family in families)
        if (!met.contains(family)) 'no text on the screen is set in $family',
    ]);
  }

  static String _quoted(InlineSpan span) {
    final words = span
        .toPlainText(includeSemanticsLabels: false)
        .replaceAll('\n', ' ')
        .trim();
    return '"${words.length > 30 ? '${words.substring(0, 29)}…' : words}"';
  }
}
