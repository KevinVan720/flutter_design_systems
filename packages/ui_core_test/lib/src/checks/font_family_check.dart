part of '../checks.dart';

/// Whether an app's own font families reach the text of a screen as the app
/// names them.
///
/// A [TextStyle] made with `package:` keeps that package when another style
/// is laid over it ([TextStyle.merge], [TextStyle.copyWith], a [Text] under a
/// [DefaultTextStyle]), and puts it before the new style's family and
/// fallbacks. Under a design system whose text styles are made so, an app's
/// `Inter` becomes `packages/my_design/Inter`: no such font is registered, and
/// the text is drawn in another without a word. A design system's text styles
/// name their registered family (`packages/my_design/Mine`) and leave
/// `package` out.
///
/// - **Every name as given**: no text on the screen, typed text included, has
///   one of [families] behind a package it was not given with, as its family
///   or as a fallback: `the text "Oat loaf" is set in
///   packages/my_design/Inter, not in Inter`.
/// - **Every name in use**: each of [families] is named by some text on the
///   screen, so a style that a part drops is found too.
///
/// It reads names, not letters: the families need no font files. A test pumps
/// a screen that names a family of its own at each place an app may, in a
/// [Text], in a button's and a field's style and in a part's theme, then:
///
/// ```dart
/// final report = await tester.runDesignCheck(
///   const DesignFontFamilyCheck(families: ['Inter', 'packages/my_fonts/Lora']),
/// );
/// expect(report, hasNoDesignProblems);
/// ```
@immutable
class DesignFontFamilyCheck implements DesignCheck {
  /// A check of [families] whose messages name [label].
  const DesignFontFamilyCheck({required this.families, this.label = ''});

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// The families the screen's own text styles name, each as [TextStyle] gives
  /// it: `Inter`, or `packages/my_fonts/Lora` for one that a package bundles.
  final List<String> families;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks the text shown under [context].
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
