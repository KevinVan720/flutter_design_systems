part of '../checks.dart';

/// Finds the actions of a dialog or a sheet that stand neither in one row nor
/// in one column.
///
/// In a column they must be equally wide, with the confirming action on top and
/// the dismissing one at the bottom. Their order in a row isn't checked. An
/// action that isn't on the screen is a problem.
///
/// Open the dialog, then:
///
/// ```dart
/// const DesignDialogActionsCheck(
///   label: 'Mine',
///   actions: ['Cancel', 'Discard', 'Save changes'],
/// ).check(tester.element(find.byType(TaskForm))).verify();
/// ```
@immutable
class DesignDialogActionsCheck implements DesignCheck {
  /// Creates the check.
  const DesignDialogActionsCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    required this.actions,
    this.tolerance = 0.5,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// The labels of the actions, as a screen reader reads them: the dismissing
  /// one first and the confirming one last. With fewer than two, nothing is
  /// checked.
  final List<String> actions;

  /// How much the widths of the actions in a column can differ, in logical
  /// pixels.
  final double tolerance;

  /// Checks the actions anywhere in the app of [context], as a dialog isn't
  /// below its page.
  DesignReport check(BuildContext context) {
    if (actions.length < 2) return DesignReport(label, const []);
    final boxes = <String, Rect>{};
    var top = context as Element;
    top.visitAncestorElements((up) {
      top = up;
      return true;
    });
    final root = top.findRenderObject();
    void visit(RenderObject n) {
      if (n is RenderBox && n.hasSize && _isControl(n)) {
        final label = _labelOf(n);
        if (label != null && actions.contains(label)) {
          // Drawn in order: the last is on top (a dialog's, over the page).
          boxes[label] = _global(n);
          return;
        }
      }
      _visitShown(n, visit);
    }

    if (root != null) visit(root);
    final named = 'actions ${actions.map((a) => '"$a"').join(', ')}';
    final missing = [
      for (final a in actions)
        if (!boxes.containsKey(a)) '"$a"',
    ];
    if (missing.isNotEmpty) {
      return DesignReport(label, [
        '$named: ${missing.join(', ')} not found as a control saying it',
      ]);
    }
    // Lines: actions whose middles stand within half the shortest's height.
    final rects = [for (final a in actions) boxes[a]!];
    final shortest = rects.map((r) => r.height).reduce(math.min);
    final lines = <List<int>>[];
    for (var i = 0; i < rects.length; i++) {
      final line = lines.where(
        (l) =>
            (rects[l.first].center.dy - rects[i].center.dy).abs() <
            shortest / 2,
      );
      if (line.isEmpty) {
        lines.add([i]);
      } else {
        line.first.add(i);
      }
    }
    if (lines.length == 1) return DesignReport(label, const []);
    final found = <String>[];
    final shared = lines.where((l) => l.length > 1).toList();
    if (shared.isNotEmpty) {
      final row = shared.first.map((i) => '"${actions[i]}"').join(' and ');
      final alone = [
        for (final l in lines)
          if (l.length == 1) '"${actions[l.single]}"',
      ];
      found.add(
        '$named: $row stand side by side and '
        '${alone.isEmpty ? 'the rest' : alone.join(' and ')} on a line of '
        'their own; they stand in one row, or each on a line of its own',
      );
      return DesignReport(label, found);
    }
    final highest = rects.indexed
        .reduce((a, b) => b.$2.top < a.$2.top ? b : a)
        .$1;
    final lowest = rects.indexed
        .reduce((a, b) => b.$2.top > a.$2.top ? b : a)
        .$1;
    final confirm = actions.length - 1;
    if (highest != confirm || lowest != 0) {
      found.add(
        '$named stacked: "${actions[highest]}" stands on top and '
        '"${actions[lowest]}" at the foot; the confirming '
        '"${actions[confirm]}" goes on top and "${actions.first}" at the foot',
      );
    }
    final widths = rects.map((r) => r.width);
    if (widths.reduce(math.max) - widths.reduce(math.min) > tolerance) {
      found.add(
        '$named stacked: ${widths.map((w) => '${_px(w)} px').join(', ')} '
        'wide; a stack is one column of one width',
      );
    }
    return DesignReport(label, found);
  }

  // The label [control]'s own node says.
  static String? _labelOf(RenderBox control) {
    String? label;
    void visit(RenderObject n) {
      if (label != null) return;
      if (n is RenderSemanticsAnnotations &&
          (n.properties.label ?? '').isNotEmpty) {
        label = n.properties.label;
        return;
      }
      if (n is RenderParagraph) {
        final t = n.text.toPlainText(includeSemanticsLabels: false).trim();
        if (t.isNotEmpty && !isIconGlyph(t)) {
          label = t;
          return;
        }
      }
      if (!identical(n, control) && n is RenderBox && _isControl(n)) return;
      _visitShown(n, visit);
    }

    visit(control);
    return label;
  }
}
