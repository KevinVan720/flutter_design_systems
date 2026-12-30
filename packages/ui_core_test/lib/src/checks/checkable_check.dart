part of '../checks.dart';

/// Finds checkboxes, radio buttons and switches that tell a screen reader they
/// are a button, and radio buttons that don't say whether they are selected.
///
/// It finds them by their state in the semantics tree, so it can't find a
/// checkbox that has no state there.
///
/// ```dart
/// const DesignCheckableCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignCheckableCheck implements DesignCheck {
  /// Creates the check.
  const DesignCheckableCheck({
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

  /// Checks the checkboxes, radio buttons and switches under [context]. Throws
  /// a [StateError] if semantics are off.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignCheckableCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final ratio = View.of(context).devicePixelRatio;
    final area = _global(root).inflate(1);
    return DesignReport(label, [
      for (final (node, rect) in _placedNodes(semantics, ratio))
        if (!node.isMergedIntoParent && area.contains(rect.center))
          ?_checkableProblem(node.getSemanticsData()),
    ]);
  }
}

// What is wrong with [d] as a checkbox, a radio or a switch; null when
// nothing is, or it is none of them.
String? _checkableProblem(SemanticsData d) {
  final f = d.flagsCollection;
  final radio = f.isInMutuallyExclusiveGroup;
  final checked = f.isChecked != CheckedState.none;
  final toggled = f.isToggled != Tristate.none;
  if (!radio && !checked && !toggled) return null;
  final name = _checkableName(d);
  if (radio && !checked) return '$name: says no checked state';
  if (f.isButton) {
    final like = radio
        ? "Flutter's Radio"
        : toggled
        ? "Flutter's Switch"
        : "Flutter's Checkbox";
    return '$name: says it is a button beside its '
        '${toggled ? 'toggled' : 'checked'} state, as $like does not';
  }
  return null;
}

// A checkable node's role and words.
String _checkableName(SemanticsData d) {
  final f = d.flagsCollection;
  final role = f.isInMutuallyExclusiveGroup
      ? 'a radio'
      : f.isToggled != Tristate.none
      ? 'a switch'
      : 'a checkbox';
  final words = d.label.replaceAll('\n', ' ').trim();
  if (words.isEmpty) return role;
  return '$role "${words.length > 32 ? '${words.substring(0, 31)}…' : words}"';
}
