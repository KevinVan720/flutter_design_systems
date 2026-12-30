part of '../checks.dart';

/// Finds a [Row], a [Column] or a [Flex] whose children need more space than it
/// has, often because the user has larger text.
///
/// Other widgets that can overflow, such as a `Stack`, aren't checked. It works
/// even if the app hides Flutter's own overflow errors.
///
/// Run it with larger text too. Put `MediaQuery(data:
/// MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)))` round
/// the screen, then:
///
/// ```dart
/// const DesignOverflowCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignOverflowCheck implements DesignCheck {
  /// Creates the check.
  const DesignOverflowCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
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

  /// How far the children can be past the end, in logical pixels.
  final double tolerance;

  /// Checks the rows and columns under [context].
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final found = <String>[];
    void visit(RenderObject node) {
      if (node is RenderFlex && node.hasSize) {
        if (_overflowOf(node) case final problem?) found.add(problem);
      }
      _visitShown(node, visit);
    }

    visit(root);
    return DesignReport(label, found);
  }

  // What overflows in [flex], "a row holding "Save" overflows its 120 px by
  // 34 px at its end"; null when its children fit.
  String? _overflowOf(RenderFlex flex) {
    final horizontal = flex.direction == Axis.horizontal;
    final extent = horizontal ? flex.size.width : flex.size.height;
    var least = 0.0;
    var most = 0.0;
    var any = false;
    flex.visitChildren((child) {
      if (child is! RenderBox || !child.hasSize) return;
      final at = (child.parentData! as FlexParentData).offset;
      final start = horizontal ? at.dx : at.dy;
      final end = start + (horizontal ? child.size.width : child.size.height);
      least = any ? math.min(least, start) : start;
      most = any ? math.max(most, end) : end;
      any = true;
    });
    if (!any) return null;
    final before = -least;
    final after = most - extent;
    if (before <= tolerance && after <= tolerance) return null;
    final ends = [
      if (before > tolerance)
        'by ${_px(before)} px at its ${horizontal ? 'left' : 'top'}',
      if (after > tolerance)
        'by ${_px(after)} px at its ${horizontal ? 'right' : 'foot'}',
    ];
    final kind = horizontal ? 'a row' : 'a column';
    return '$kind holding ${_holding(flex)} overflows its ${_px(extent)} px '
        '${ends.join(' and ')}';
  }

  // What [flex] holds, for a message: its first control, else its first
  // words.
  static String _holding(RenderFlex flex) {
    String? found;
    void visit(RenderObject n) {
      if (found != null) return;
      if (n is RenderBox && n.hasSize && _isControl(n)) {
        found = _nameOf(n);
        return;
      }
      if (n is RenderParagraph) {
        final t = n.text.toPlainText(includeSemanticsLabels: false).trim();
        if (t.isNotEmpty && !isIconGlyph(t)) {
          found = '"${t.length > 30 ? '${t.substring(0, 29)}…' : t}"';
          return;
        }
      }
      _visitShown(n, visit);
    }

    visit(flex);
    return found ?? 'no words';
  }
}
