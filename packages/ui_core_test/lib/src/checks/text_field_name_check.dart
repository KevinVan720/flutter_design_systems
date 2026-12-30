part of '../checks.dart';

/// Finds text fields that have no name for a screen reader: neither a label,
/// nor a hint, nor a tooltip.
///
/// The name must be on the field's own semantics node. A label beside the
/// field, such as in a `GestureDetector` that focuses it, doesn't count.
///
/// ```dart
/// const DesignTextFieldNameCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignTextFieldNameCheck implements DesignCheck {
  /// Creates the check.
  const DesignTextFieldNameCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks the text fields under [context]. Throws a [StateError] if semantics
  /// are off.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignTextFieldNameCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final ratio = View.of(context).devicePixelRatio;
    final area = _global(root).inflate(1);
    return DesignReport(label, [
      for (final (node, rect) in _placedNodes(semantics, ratio))
        if (!node.isMergedIntoParent && area.contains(rect.center))
          ?_unnamedField(node.getSemanticsData(), rect),
    ]);
  }
}

// What is wrong with [d], placed at [rect], as a text field: null when it
// has a name, or is no text field.
String? _unnamedField(SemanticsData d, Rect rect) {
  if (!d.flagsCollection.isTextField) return null;
  if ([d.label, d.hint, d.tooltip].any((w) => w.trim().isNotEmpty)) {
    return null;
  }
  final value = d.value.replaceAll('\n', ' ').trim();
  final showing = value.isEmpty
      ? ''
      : ' showing "${value.length > 24 ? '${value.substring(0, 23)}…' : value}"';
  return 'a text field$showing at ${_px(rect.left)}, ${_px(rect.top)} '
      '(${_px(rect.width)} × ${_px(rect.height)}): says no name, so a '
      'screen reader reads it as "text field" alone; give it a label on its '
      "own node (TextField's labelText, a RawInputDecorator's label, or a "
      'Semantics label round it), not one beside it';
}
