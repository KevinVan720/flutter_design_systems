/// What a screen reader gets of a chat message. Not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../chat.dart' show RawChatMessage;
import 'browser_menu.dart';
import 'semantics_proxy.dart';

/// Marks the button that sends a failed message again.
const SemanticsTag _retryTag = SemanticsTag('RawChatMessage.retry');

/// Tells the buttons in a [RawChatMessage] how the message is sent again.
class ChatRetryScope extends InheritedWidget {
  /// Gives [retry] to the buttons in [child].
  const ChatRetryScope({super.key, required this.retry, required super.child});

  /// Sends the message again; null when it can't be.
  final VoidCallback? retry;

  /// Whether [onPressed] sends the message round [context] again; null outside
  /// a message.
  static bool? sends(BuildContext context, VoidCallback? onPressed) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChatRetryScope>();
    if (scope == null) return null;
    return onPressed != null && onPressed == scope.retry;
  }

  /// Marks [button] when it [sends] the message again. Null for [sends] is
  /// outside a message.
  static Widget mark(Widget button, {required bool? sends}) => sends == null
      ? button
      : Semantics(tagForChildren: sends ? _retryTag : null, child: button);

  @override
  bool updateShouldNotify(ChatRetryScope oldWidget) => retry != oldWidget.retry;
}

/// Makes a message one sentence for a screen reader.
class ChatMessageSemantics extends SingleChildRenderObjectWidget {
  /// Reads [child] as [label].
  const ChatMessageSemantics({
    super.key,
    required this.label,
    required this.retryLabel,
    required this.retry,
    super.child,
  });

  /// The sentence.
  final String label;

  /// The name of the button that sends the message again.
  final String retryLabel;

  /// Sends the message again; null when it can't be.
  final VoidCallback? retry;

  @override
  RenderChatMessageSemantics createRenderObject(BuildContext context) =>
      RenderChatMessageSemantics(
        label: label,
        retryLabel: retryLabel,
        retry: retry,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderChatMessageSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..retryLabel = retryLabel
      ..retry = retry
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of a [ChatMessageSemantics].
///
/// Links and buttons in the message stay reachable. When none of them sends a
/// failed message again, it offers that itself.
class RenderChatMessageSemantics extends RenderSemanticsProxy {
  /// Reads the message as [label].
  RenderChatMessageSemantics({
    required this._label,
    required this._retryLabel,
    required this._retry,
    required this._textDirection,
    RenderBox? child,
  }) : super(child);

  /// The height of the button to send the message again, on the web.
  static const double _footHeight = 24;

  /// The sentence.
  String get label => _label;
  String _label;
  set label(String value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  /// The name of the button that sends the message again.
  String get retryLabel => _retryLabel;
  String _retryLabel;
  set retryLabel(String value) {
    if (value == _retryLabel) return;
    _retryLabel = value;
    markNeedsSemanticsUpdate();
  }

  /// Sends the message again; null when it can't be.
  VoidCallback? get retry => _retry;
  VoidCallback? _retry;
  set retry(VoidCallback? value) {
    if (value == _retry) return;
    _retry = value;
    markNeedsSemanticsUpdate();
  }

  @override
  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  @override
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  // The button along the foot, kept so its node keeps its id.
  SemanticsNode? _foot;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true
      ..label = _label
      ..textDirection = _textDirection;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final retry = _retry;
    final kept = <SemanticsNode>[];
    var said = config;
    // Merged into a node round it (a MergeSemantics), the message has no
    // controls of its own to hold.
    final merged = node.isMergedIntoParent;
    if (!merged) kept.addAll(children.where((node) => _holds(node, _acts)));
    if (retry != null) {
      // A button that is no RawButton, or does more than call it (a tick under
      // the finger), is the one with its name.
      final offered = kept.any(
        (node) => _holds(node, _sends) || _holds(node, _isNamedRetry),
      );
      if (!offered) {
        if (RawBrowserMenu.inBrowser && !merged) {
          kept.add(_footButton(node.rect, retry));
        } else {
          said = config.copy()
            ..customSemanticsActions = {
              CustomSemanticsAction(label: _retryLabel): retry,
            };
        }
      }
    }
    node.updateWith(config: said, childrenInInversePaintOrder: kept);
  }

  // Whether [node] is the button [test] looks for, or is drawn round it, as
  // a tap target's is.
  static bool _holds(SemanticsNode node, bool Function(SemanticsNode) test) {
    if (test(node)) return true;
    var holds = false;
    node.visitChildren((child) => !(holds = _holds(child, test)));
    return holds;
  }

  static bool _sends(SemanticsNode node) => node.isTagged(_retryTag);

  // Whether a screen reader can do something with [node] itself.
  static bool _acts(SemanticsNode node) {
    final data = node.getSemanticsData();
    return _actions.any(data.hasAction);
  }

  static const List<SemanticsAction> _actions = [
    SemanticsAction.tap,
    SemanticsAction.longPress,
    SemanticsAction.increase,
    SemanticsAction.decrease,
    SemanticsAction.expand,
    SemanticsAction.collapse,
    SemanticsAction.customAction,
  ];

  bool _isNamedRetry(SemanticsNode node) {
    final data = node.getSemanticsData();
    return data.label == _retryLabel && data.hasAction(SemanticsAction.tap);
  }

  SemanticsNode _footButton(Rect message, VoidCallback retry) {
    final height = message.height < _footHeight ? message.height : _footHeight;
    return (_foot ??= SemanticsNode(showOnScreen: showOnScreen))
      ..rect = Rect.fromLTRB(
        message.left,
        message.bottom - height,
        message.right,
        message.bottom,
      )
      ..updateWith(
        config: SemanticsConfiguration()
          ..isSemanticBoundary = true
          ..isButton = true
          ..isEnabled = true
          ..label = _retryLabel
          ..textDirection = _textDirection
          ..onTap = retry,
        childrenInInversePaintOrder: const [],
      );
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _foot = null;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', _label))
      ..add(StringProperty('retryLabel', _retryLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('retry', _retry));
  }
}
