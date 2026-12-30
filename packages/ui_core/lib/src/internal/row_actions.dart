// A swipe row's actions on the row's own semantics node: the row's render
// object, and the target a row's node holds to take them.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// Marks the content of a swipe row.
class RowActionsScope extends InheritedWidget {
  /// Marks [child].
  const RowActionsScope({super.key, required super.child});

  /// Whether [context] is in a swipe row.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowActionsScope>() != null;

  @override
  bool updateShouldNotify(RowActionsScope oldWidget) => false;
}

/// [from] and what is below it, as long as each has a single child.
Iterable<RenderObject> _chainDown(RenderObject? from) sync* {
  var node = from;
  while (node != null) {
    yield node;
    node = node is RenderObjectWithChildMixin<RenderObject> ? node.child : null;
  }
}

/// The semantics of a swipe row. It offers the [actions] itself, unless the
/// content has a [RenderRowActionsTarget] that does.
class RenderRowActions extends RenderSemanticsProxy {
  /// A swipe row round [child], with [actions].
  RenderRowActions({required this._actions, RenderBox? child}) : super(child);

  /// The actions of the row.
  Map<CustomSemanticsAction, VoidCallback> get actions => _actions;
  Map<CustomSemanticsAction, VoidCallback> _actions;
  set actions(Map<CustomSemanticsAction, VoidCallback> value) {
    if (mapEquals(value, _actions)) return;
    _actions = value;
    markNeedsSemanticsUpdate();
    _target?.markNeedsSemanticsUpdate();
  }

  RenderRowActionsTarget? _target;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_actions.isEmpty) return;
    final chain = _chainDown(child);
    if (chain.any((n) => n is RenderRowActionsTarget)) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = chain.any(
        (n) => n is RenderMergeSemantics,
      )
      ..customSemanticsActions = _actions;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<String>('actions', [
        for (final a in _actions.keys) a.label ?? '',
      ]),
    );
  }
}

/// Offers the actions of the swipe row round it, when each widget between them
/// has a single child.
class RenderRowActionsTarget extends RenderSemanticsProxy {
  /// A target round [child].
  RenderRowActionsTarget([super.child]);

  RenderRowActions? _row;

  RenderRowActions? _findRow() {
    var node = parent;
    while (node != null) {
      if (node is RenderRowActions) return node;
      if (node is RenderRowActionsTarget ||
          node is! RenderObjectWithChildMixin<RenderObject>) {
        return null;
      }
      node = node.parent;
    }
    return null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _row = _findRow();
    if (_row != null) {
      _row!._target = this;
      _row!.markNeedsSemanticsUpdate();
    }
  }

  @override
  void detach() {
    final row = _row;
    if (row != null && row._target == this) {
      row._target = null;
      row.markNeedsSemanticsUpdate();
    }
    _row = null;
    super.detach();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final row = _findRow();
    if (row == null || row.actions.isEmpty) return;
    config.customSemanticsActions = row.actions;
  }
}

/// The widget of a [RenderRowActionsTarget].
class RowActionsTarget extends SingleChildRenderObjectWidget {
  /// A target round [child].
  const RowActionsTarget({super.key, super.child});

  @override
  RenderRowActionsTarget createRenderObject(BuildContext context) =>
      RenderRowActionsTarget();
}

/// The widget of a [RenderRowActions].
class RowActions extends SingleChildRenderObjectWidget {
  /// A swipe row round [child], with [actions].
  const RowActions({super.key, required this.actions, super.child});

  /// The actions of the row.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  @override
  RenderRowActions createRenderObject(BuildContext context) =>
      RenderRowActions(actions: actions);

  @override
  void updateRenderObject(BuildContext context, RenderRowActions renderObject) {
    renderObject.actions = actions;
  }
}
