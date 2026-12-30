part of '../checks.dart';

/// Finds tooltips that a screen reader reads apart from their control, because
/// they are on a semantics node round it.
///
/// Flutter's `Tooltip` and ui_core's `RawTooltip` put the text on the control's
/// own node.
///
/// ```dart
/// const DesignTooltipNodeCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignTooltipNodeCheck implements DesignCheck {
  /// Creates the check.
  const DesignTooltipNodeCheck({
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

  /// Checks the tooltips under [context]. Throws a [StateError] if semantics
  /// are off.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignTooltipNodeCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final ratio = View.of(context).devicePixelRatio;
    final area = _global(root).inflate(1);
    return DesignReport(label, [
      for (final (node, rect) in _placedNodes(semantics, ratio))
        if (!node.isMergedIntoParent && area.contains(rect.center))
          ?_tipApart(node, rect),
    ]);
  }
}

// What is wrong with [node]'s tooltip, placed at [rect]: null when it has
// none, is a control's own, or tips no control under it.
String? _tipApart(SemanticsNode node, Rect rect) {
  final d = node.getSemanticsData();
  final tip = d.tooltip.replaceAll('\n', ' ').trim();
  if (tip.isEmpty || _actsNode(d)) return null;
  SemanticsNode? control;
  void find(SemanticsNode n) {
    if (control != null || n.isMergedIntoParent) return;
    if (_actsNode(n.getSemanticsData())) {
      control = n;
      return;
    }
    n.visitChildren((child) {
      find(child);
      return control == null;
    });
  }

  node.visitChildren((child) {
    find(child);
    return control == null;
  });
  final tipped = control;
  if (tipped == null) return null;
  final shown = tip.length > 32 ? '${tip.substring(0, 31)}…' : tip;
  return 'the tip "$shown" at ${_px(rect.left)}, ${_px(rect.top)} '
      '(${_px(rect.width)} × ${_px(rect.height)}) is on a node over '
      '${_controlName(tipped.getSemanticsData())}, not on its own: a screen '
      'reader reads the tip apart from the control; merge it into the '
      "control's node, as Flutter's Tooltip and RawTooltip do";
}

// Whether [d] is a control: it takes a tap or a step, or says a control's
// role or state.
bool _actsNode(SemanticsData d) {
  final f = d.flagsCollection;
  return d.hasAction(SemanticsAction.tap) ||
      d.hasAction(SemanticsAction.longPress) ||
      d.hasAction(SemanticsAction.increase) ||
      d.hasAction(SemanticsAction.decrease) ||
      f.isButton ||
      f.isLink ||
      f.isTextField ||
      f.isSlider ||
      f.isInMutuallyExclusiveGroup ||
      f.isChecked != CheckedState.none ||
      f.isToggled != Tristate.none;
}

// A control's role and words, for a message.
String _controlName(SemanticsData d) {
  final f = d.flagsCollection;
  final role = f.isTextField
      ? 'a text field'
      : f.isLink
      ? 'a link'
      : f.isSlider
      ? 'a slider'
      : f.isToggled != Tristate.none
      ? 'a switch'
      : f.isInMutuallyExclusiveGroup
      ? 'a radio'
      : f.isChecked != CheckedState.none
      ? 'a checkbox'
      : f.isButton
      ? 'a button'
      : 'a control';
  final words = d.label.replaceAll('\n', ' ').trim();
  if (words.isEmpty) return role;
  return '$role "${words.length > 32 ? '${words.substring(0, 31)}…' : words}"';
}
