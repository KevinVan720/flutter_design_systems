part of '../checks.dart';

/// Finds text fields whose semantics nodes change while the user types. Such a
/// field can lose letters in a browser, and a screen reader loses its place.
///
/// It checks only fields built with a [RawInputDecorator]. Read the fields,
/// type something, then check them:
///
/// ```dart
/// const check = DesignFieldNodesCheck(label: 'Mine');
/// final empty = check.read(tester.element(find.byType(TaskList)));
/// await tester.enterText(find.byType(EditableText), 'p');
/// await tester.pump();
/// check.check(empty, tester.element(find.byType(TaskList))).verify();
/// ```
@immutable
class DesignFieldNodesCheck {
  /// Creates the check.
  const DesignFieldNodesCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// Reads the fields under [context], for [check]. Throws a [StateError] if
  /// semantics are off.
  DesignFieldNodes read(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null ||
        root.owner?.semanticsOwner == null ||
        !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignFieldNodesCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final fields = <Element, _FieldNodes>{};
    void find(Element e) {
      if (e.widget is RawInputDecorator) {
        if (_fieldNodesOf(e) case final nodes?) fields[e] = nodes;
      }
      e.visitChildren(find);
    }

    find(context as Element);
    return DesignFieldNodes._(fields);
  }

  /// Compares the fields in [before] with the same fields now. One that is gone
  /// isn't reported.
  DesignReport check(DesignFieldNodes before, BuildContext context) {
    final now = read(context)._fields;
    final problems = <String>[];
    for (final MapEntry(key: field, value: was) in before._fields.entries) {
      final after = now[field];
      if (after == null) continue;
      final name = was.name;
      if (after.entry != was.entry) {
        problems.add(
          '$name: its text entry moved from node #${was.entry} to node '
          '#${after.entry} as its text changed: on the web that is a new '
          'input, and the keys typed meanwhile are lost',
        );
      }
      for (final MapEntry(key: id, value: role) in was.nodes.entries) {
        final nowRole = after.nodes[id];
        if (nowRole == role) continue;
        problems.add(
          nowRole == null
              ? '$name: node #$id, $role, is gone'
              : '$name: node #$id, $role, is now $nowRole',
        );
      }
    }
    return DesignReport(label, problems);
  }
}

/// The semantics nodes of the fields on a screen, from
/// [DesignFieldNodesCheck.read].
@immutable
class DesignFieldNodes {
  const DesignFieldNodes._(this._fields);

  final Map<Element, _FieldNodes> _fields;

  /// How many fields were found.
  int get length => _fields.length;
}

// One field's nodes: its entry's node and every node from the field's own
// down, each with its role, and the field's name for messages.
typedef _FieldNodes = ({int entry, Map<int, String> nodes, String name});

// The nodes of the field [e] builds, if it holds a text entry and is shown.
_FieldNodes? _fieldNodesOf(Element e) {
  final box = e.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize || !_isShown(box)) {
    return null;
  }
  RenderEditable? editable;
  void findEntry(RenderObject r) {
    if (editable != null) return;
    if (r is RenderEditable) {
      editable = r;
      return;
    }
    r.visitChildren(findEntry);
  }

  findEntry(box);
  final entry = editable;
  if (entry == null) return null;
  SemanticsNode? nodeOf(RenderObject r) {
    for (RenderObject? up = r; up != null; up = up.parent) {
      final own = up.debugSemantics;
      if (own == null) continue;
      // A node merged into another is read as the one it merges into.
      var node = own;
      while (node.isMergedIntoParent) {
        final parent = node.parent;
        if (parent == null) break;
        node = parent;
      }
      return node;
    }
    return null;
  }

  final entryNode = nodeOf(entry);
  final fieldNode = nodeOf(box);
  if (entryNode == null || fieldNode == null) return null;
  final nodes = <int, String>{};
  void visit(SemanticsNode n) {
    if (n.isMergedIntoParent) return;
    nodes[n.id] = _nodeRole(n.getSemanticsData());
    n.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(fieldNode);
  final label = (e.widget as RawInputDecorator).labelText?.trim() ?? '';
  return (
    entry: entryNode.id,
    nodes: nodes,
    name: label.isEmpty ? 'a field (${_nameOf(box)})' : 'a field "$label"',
  );
}

// A node's role, for a message.
String _nodeRole(SemanticsData d) {
  final f = d.flagsCollection;
  if (f.isTextField) return 'a text entry';
  if (_actsNode(d)) return 'a control';
  return 'a group';
}
