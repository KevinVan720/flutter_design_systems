/// A header that opens and closes the content below it, and a group of these.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'internal/browser_menu.dart';
import 'internal/fading_in.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable_heading.dart';
import 'roving_focus.dart' show RawRovingFocusGroup;
import 'roving_focus_intent.dart';

/// What a [RawDisclosure]'s builders get to draw the header and the content.
///
/// {@category Controls}
@immutable
class RawDisclosureDetails {
  /// Made by the disclosure.
  const RawDisclosureDetails({
    required this.isExpanded,
    required this.animation,
    required this.toggle,
  });

  /// Whether it is open. It changes at once, before the content has moved.
  final bool isExpanded;

  /// How far the content is open, from 0 to 1. A spring can go past both, so
  /// limit it for a `heightFactor` or an `Opacity`.
  final Animation<double> animation;

  /// Opens or closes it, as the `onPressed` of the header. Null when the
  /// disclosure is disabled.
  final VoidCallback? toggle;
}

/// Builds the header or the content of a [RawDisclosure].
///
/// {@category Controls}
typedef RawDisclosureBuilder = Widget Function(
  BuildContext context,
  RawDisclosureDetails details,
);

/// Lays out the [header] and the content [body], which is null while it is
/// closed.
///
/// {@category Controls}
typedef RawDisclosureLayoutBuilder = Widget Function(
  BuildContext context,
  Widget header,
  Widget? body,
);

/// A header that opens and closes the content below it, as Material's
/// `ExpansionTile` does.
///
/// [headerBuilder] builds the header, a `RawButton` that calls
/// [RawDisclosureDetails.toggle]. [bodyBuilder] builds the content, and lets it
/// grow or fade with [RawDisclosureDetails.animation].
///
/// It keeps itself whether it is open, unless you give [expanded] or a
/// [controller]. In a [RawAccordion], give it a [value].
///
/// ```dart
/// RawDisclosure(
///   headerBuilder: (context, details) => RawButton(
///     onPressed: details.toggle,
///     semanticLabel: 'Shipping',
///     excludeSemantics: true,
///     builder: (context, states, _) => const Text('Shipping'),
///   ),
///   bodyBuilder: (context, details) => SizeTransition(
///     sizeFactor: details.animation,
///     child: const Text('Ships in two days.'),
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawDisclosure extends StatefulWidget {
  /// A header from [headerBuilder] that opens the content from [bodyBuilder].
  const RawDisclosure({
    super.key,
    required this.headerBuilder,
    required this.bodyBuilder,
    this.layoutBuilder,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.controller,
    this.value,
    this.enabled = true,
    this.heading = false,
    this.headingLevel,
    this.regionLabel,
    this.maintainState = false,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.followsReduceMotion = true,
  }) : assert(
         expanded == null || controller == null,
         'expanded or controller, not both',
       ),
       assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// Builds the header: a button that calls [RawDisclosureDetails.toggle].
  ///
  /// When the button should be narrower than its row, align it in
  /// [layoutBuilder] and not here, so that a screen reader finds it where it
  /// can be pressed.
  final RawDisclosureBuilder headerBuilder;

  /// Builds the content. Let it appear with [RawDisclosureDetails.animation].
  final RawDisclosureBuilder bodyBuilder;

  /// Lays out the header and the content; null puts the content below the
  /// header.
  final RawDisclosureLayoutBuilder? layoutBuilder;

  /// Whether it is open; null lets it keep this itself, from
  /// [initiallyExpanded] on. Not used in a [RawAccordion].
  final bool? expanded;

  /// Whether it is open at the start, when nothing else decides it.
  final bool initiallyExpanded;

  /// Called with the new state when the user opens or closes it.
  final ValueChanged<bool>? onExpansionChanged;

  /// The controller to open and close it with, which you dispose. Give this or
  /// [expanded], not both.
  final ExpansibleController? controller;

  /// Its value in a [RawAccordion]; null when it doesn't belong to one.
  final Object? value;

  /// Whether the user can open and close it.
  final bool enabled;

  /// Whether a screen reader also reads the header as a heading.
  final bool heading;

  /// The level of the heading, from 1 to 6; null gives none. Only used with
  /// [heading].
  final int? headingLevel;

  /// The name of the content for a screen reader, usually the text of the
  /// header; null gives none.
  final String? regionLabel;

  /// Whether the content stays built while it is closed, so that it keeps its
  /// state, such as the text in a field.
  final bool maintainState;

  /// How the content opens and closes; [RawMotion.none] does it at once.
  final RawMotion motion;

  /// Whether it opens at once and fades in when the user has Reduce Motion on.
  /// When false, it uses [motion] then too.
  final bool followsReduceMotion;

  @override
  State<RawDisclosure> createState() => _RawDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawDisclosureBuilder>.has(
          'headerBuilder',
          headerBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDisclosureBuilder>.has(
          'bodyBuilder',
          bodyBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDisclosureLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpansibleController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('heading', value: heading, ifTrue: 'heading'))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'maintainState',
          value: maintainState,
          ifTrue: 'maintainState',
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.spring(dampingRatio: 1, stiffness: 700),
        ),
      )
      ..add(
        FlagProperty(
          'followsReduceMotion',
          value: followsReduceMotion,
          ifFalse: 'moves under Reduce Motion',
        ),
      );
  }
}

class _RawDisclosureState extends State<RawDisclosure>
    with TickerProviderStateMixin {
  late bool _own = widget.initiallyExpanded;
  _AccordionScope? _group;
  // The state the region last moved to; null before the first.
  bool? _shown;
  late final AnimationController _presence = AnimationController.unbounded(
    vsync: this,
  )..addStatusListener(_moved);
  // Fades the region in under Reduce Motion, where its height is there at
  // once; null until it first does.
  AnimationController? _fade;
  // Round the header and the region, taking no focus themselves.
  final FocusNode _headerArea = FocusNode(
    debugLabel: 'RawDisclosure header',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _bodyArea = FocusNode(
    debugLabel: 'RawDisclosure region',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The region's node, which the header controls.
  late final String _regionId = 'RawDisclosure ${shortHash(this)}';

  bool get _inGroup => _group != null && widget.value != null;

  bool get _isExpanded {
    if (_inGroup) return _group!.isExpanded(widget.value);
    return widget.controller?.isExpanded ?? widget.expanded ?? _own;
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_sync);
    _bodyArea.addListener(_bodyFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = context.dependOnInheritedWidgetOfExactType<_AccordionScope>();
    if (group?.headers != _group?.headers) {
      _group?.headers.remove(this);
      group?.headers.add(this);
    }
    _group = group;
    _sync();
  }

  @override
  void didUpdateWidget(RawDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_sync);
      widget.controller?.addListener(_sync);
    }
    _sync();
  }

  @override
  void dispose() {
    _group?.headers.remove(this);
    widget.controller?.removeListener(_sync);
    _bodyArea.removeListener(_bodyFocusChanged);
    _presence.dispose();
    _fade?.dispose();
    _headerArea.dispose();
    _bodyArea.dispose();
    super.dispose();
  }

  // The animation started or stopped: the region comes or goes.
  void _moved(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  // The focus left the region while it shuts: it leaves the tab order now.
  void _bodyFocusChanged() {
    if (mounted && _shown == false) setState(() {});
  }

  // Moves the region to the state in force, and the focus out of a region
  // that shuts round it.
  void _sync() {
    final expanded = _isExpanded;
    final shown = _shown;
    if (shown == expanded) return;
    _shown = expanded;
    if (shown == null) {
      // The first state: there, not moving.
      _presence.value = expanded ? 1 : 0;
      return;
    }
    if (!expanded) _keepFocus();
    final asked = RawMotionScope.of(context);
    final mode = asked == RawMotionMode.reduced && !widget.followsReduceMotion
        ? RawMotionMode.full
        : asked;
    widget.motion.drive(
      _presence,
      expanded ? 1 : 0,
      mode: mode == RawMotionMode.full ? mode : RawMotionMode.off,
    );
    if (expanded && mode == RawMotionMode.reduced) {
      final fade = _fade ??= AnimationController(vsync: this);
      fade.value = 0;
      widget.motion.drive(fade, 1, mode: mode, effects: true);
    } else {
      _fade?.value = 1;
    }
    if (widget.controller != null && mounted) setState(() {});
  }

  // The header's control: the first node in it that Tab reaches.
  FocusNode? get _control {
    for (final node in _headerArea.descendants) {
      if (node.canRequestFocus && !node.skipTraversal) return node;
    }
    return null;
  }

  // Shutting with the focus inside: to the header's control, before the
  // region leaves the tab order.
  void _keepFocus() {
    if (!_bodyArea.hasFocus) return;
    _control?.requestFocus();
  }

  void _toggle() {
    final next = !_isExpanded;
    if (_inGroup) {
      if (!_group!.toggle(widget.value)) return;
    } else if (widget.controller case final controller?) {
      next ? controller.expand() : controller.collapse();
    } else if (widget.expanded == null) {
      setState(() => _own = next);
      _sync();
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final expanded = _isExpanded;
    final details = RawDisclosureDetails(
      isExpanded: expanded,
      animation: _presence,
      toggle: widget.enabled ? _toggle : null,
    );
    final words = RawWidgetsLocalizations.of(context);
    final region = expanded || _presence.isAnimating || _presence.value > 0;
    // Open in an accordion that keeps one open: a press leaves it so, and
    // the header offers no Collapse.
    final kept = _inGroup && expanded && !_group!.canShut(widget.value);
    final control = Semantics(
      expanded: expanded,
      controlsNodes: expanded ? {_regionId} : null,
      // TalkBack says whether it is open only where it can also change that.
      onExpand: widget.enabled && !expanded ? _toggle : null,
      onCollapse: widget.enabled && expanded && !kept ? _toggle : null,
      onTapHint: widget.enabled && !kept
          ? (expanded ? words.expandedIconTapHint : words.collapsedIconTapHint)
          : null,
      child: Focus(
        focusNode: _headerArea,
        includeSemantics: false,
        child: widget.headerBuilder(context, details),
      ),
    );
    final header = widget.heading
        ? RawPressableHeading(level: widget.headingLevel, child: control)
        : MergeSemantics(child: control);
    Widget? body;
    if (region || widget.maintainState) {
      final shown = FadingIn(
        opacity: _fade ?? kAlwaysCompleteAnimation,
        child: widget.bodyBuilder(context, details),
      );
      final label = widget.regionLabel;
      body = Semantics(
        container: true,
        explicitChildNodes: true,
        identifier: _regionId,
        role: label == null ? null : SemanticsRole.region,
        label: label,
        // On the web the header's link to the region is made once, in the
        // frame it opens, and a region with no height yet isn't in the page.
        child: RawBrowserMenu.inBrowser
            ? ConstrainedBox(
                constraints: BoxConstraints(minHeight: expanded ? 0.01 : 0),
                child: shown,
              )
            : shown,
      );
      body = ExcludeSemantics(excluding: !expanded, child: body);
      body = Focus(
        focusNode: _bodyArea,
        includeSemantics: false,
        // Shutting, its controls leave the tab order, once the focus is
        // out of them.
        child: ExcludeFocus(
          excluding: !expanded && !_bodyArea.hasFocus,
          child: body,
        ),
      );
      // Kept while shut: the same widgets open and shut, so the body's
      // state (a field's text, a scroll offset) lives on.
      if (widget.maintainState) {
        body = Offstage(
          offstage: !region,
          child: TickerMode(enabled: region, child: body),
        );
      }
    }
    return widget.layoutBuilder?.call(context, header, body) ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [header, ?body],
        );
  }
}

/// A group of [RawDisclosure]s, each with a value, that knows which of them are
/// open.
///
/// It draws nothing: [child] holds the disclosures, in your own layout. Set
/// [multiple] to false to have only one open at a time.
///
/// It keeps which are open itself, unless you give [expanded]. The arrow keys,
/// Home and End move between the headers.
///
/// ```dart
/// RawAccordion<String>(
///   multiple: false,
///   child: Column(
///     children: [
///       for (final topic in const ['Shipping', 'Returns'])
///         RawDisclosure(
///           value: topic,
///           heading: true,
///           headerBuilder: (context, details) => RawButton(
///             onPressed: details.toggle,
///             semanticLabel: topic,
///             excludeSemantics: true,
///             builder: (context, states, _) => Text(topic),
///           ),
///           bodyBuilder: (context, details) => SizeTransition(
///             sizeFactor: details.animation,
///             child: Text('About $topic'),
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawAccordion<T> extends StatefulWidget {
  /// A group for the disclosures in [child].
  const RawAccordion({
    super.key,
    required this.child,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.orientation = Axis.vertical,
    this.loop = true,
    this.homeAndEnd = true,
    this.shortcuts,
  }) : assert(
         multiple || (expanded?.length ?? initiallyExpanded.length) <= 1,
         'one open at most when not multiple',
       );

  /// The disclosures, in your own layout.
  final Widget child;

  /// The values of the open ones; null lets the accordion keep them, from
  /// [initiallyExpanded] on.
  final Set<T>? expanded;

  /// The values of those that are open at the start, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open ones when the user opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open. When false, opening one closes the other.
  final bool multiple;

  /// Whether the user can close the open one when only one can be open. When
  /// false, one always stays open. Only used when [multiple] is false.
  final bool collapsible;

  /// The direction in which the headers follow each other, for the arrow keys.
  final Axis orientation;

  /// Whether an arrow key goes from the last header to the first, and back.
  final bool loop;

  /// Whether Home and End go to the first and the last header.
  final bool homeAndEnd;

  /// The shortcuts that move between the headers. Null uses
  /// [RawRovingFocusGroup.defaultShortcuts]; an empty map turns them off.
  final Map<ShortcutActivator, Intent>? shortcuts;

  @override
  State<RawAccordion<T>> createState() => _RawAccordionState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'single'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(
        EnumProperty<Axis>(
          'orientation',
          orientation,
          defaultValue: Axis.vertical,
        ),
      )
      ..add(FlagProperty('loop', value: loop, ifFalse: 'no loop'))
      ..add(
        FlagProperty(
          'homeAndEnd',
          value: homeAndEnd,
          ifFalse: 'no Home and End',
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      );
  }
}

class _RawAccordionState<T> extends State<RawAccordion<T>> {
  late Set<T> _own = {...widget.initiallyExpanded};
  // Its sections' disclosures, as they join.
  final Set<_RawDisclosureState> _headers = {};
  // The arrows' move, which an [Actions] round the accordion may override.
  late final Action<RawRovingFocusIntent> _move =
      Action<RawRovingFocusIntent>.overridable(
        defaultAction: _HeaderMove(this),
        context: context,
      );

  Set<T> get _open => widget.expanded ?? _own;

  // Opens or shuts [value]'s section as its header asks; false when the
  // policies keep it as it is.
  bool _toggle(Object? value) {
    if (value is! T) return false;
    final open = _open;
    final Set<T> next;
    if (open.contains(value)) {
      if (!widget.multiple && !widget.collapsible) return false;
      next = {...open}..remove(value);
    } else {
      next = widget.multiple ? {...open, value} : {value};
    }
    if (widget.expanded == null) setState(() => _own = next);
    widget.onExpansionChanged?.call(next);
    return true;
  }

  // Whether [value]'s open section shuts on a press.
  bool _canShut(Object? value) => widget.multiple || widget.collapsible;

  // The section whose header has the focus.
  _RawDisclosureState? _focused() {
    for (final header in _headers) {
      if (header._headerArea.hasFocus) return header;
    }
    return null;
  }

  // Moves the focus from the focused header, [move]; the key is taken
  // whether or not the focus could move.
  bool _moveFocus(RawRovingFocusMove move) {
    final from = _focused();
    final at = from?._control;
    if (at == null) return false;
    final nodes = [for (final header in _headers) ?header._control];
    final all = ReadingOrderTraversalPolicy.sort(nodes).toList();
    final n = all.length;
    final i = all.indexOf(at);
    if (i < 0) return false;
    int? to;
    switch (move) {
      case RawRovingFocusMove.first:
        to = 0;
      case RawRovingFocusMove.last:
        to = n - 1;
      case RawRovingFocusMove.next:
        to = i + 1 < n ? i + 1 : (widget.loop ? 0 : null);
      case RawRovingFocusMove.previous:
        to = i > 0 ? i - 1 : (widget.loop ? n - 1 : null);
    }
    if (to != null && to != i) all[to].requestFocus();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts =
        widget.shortcuts ??
        RawRovingFocusGroup.defaultShortcuts(
          orientation: widget.orientation,
          homeAndEnd: widget.homeAndEnd,
          textDirection: Directionality.of(context),
        );
    return _AccordionScope(
      open: Set.unmodifiable(_open),
      toggle: _toggle,
      canShut: _canShut,
      kept: !widget.multiple && !widget.collapsible,
      headers: _headers,
      child: Shortcuts(
        shortcuts: shortcuts,
        // The keys alone: no node of its own round the sections.
        includeSemantics: false,
        child: Actions(
          actions: {RawRovingFocusIntent: _move},
          child: widget.child,
        ),
      ),
    );
  }
}

// The arrows' move between an accordion's headers: enabled while one has
// the focus, so a key pressed elsewhere in it (in an open region) goes on. A
// group in an open region finds this one as the action that overrides its own
// ([callingAction]), and keeps its own.
class _HeaderMove extends Action<RawRovingFocusIntent> {
  _HeaderMove(this._accordion);

  final _RawAccordionState<Object?> _accordion;

  bool get _isOwn => _accordion.mounted && _accordion._focused() != null;

  @override
  bool isEnabled(RawRovingFocusIntent intent) =>
      _isOwn || (callingAction?.isEnabled(intent) ?? false);

  @override
  Object? invoke(RawRovingFocusIntent intent) => _isOwn
      ? _accordion._moveFocus(intent.move)
      : callingAction?.invoke(intent);
}

// What an accordion's disclosures read of it.
class _AccordionScope extends InheritedWidget {
  const _AccordionScope({
    required this.open,
    required this.toggle,
    required this.canShut,
    required this.kept,
    required this.headers,
    required super.child,
  });

  final Set<Object?> open;
  final bool Function(Object? value) toggle;
  final bool Function(Object? value) canShut;
  // Whether one stays open once one is (canShut's answer, for a rebuild).
  final bool kept;
  // The sections' disclosures, which join and leave it themselves.
  final Set<_RawDisclosureState> headers;

  bool isExpanded(Object? value) => open.contains(value);

  @override
  bool updateShouldNotify(_AccordionScope oldWidget) =>
      !setEquals(open, oldWidget.open) ||
      kept != oldWidget.kept ||
      headers != oldWidget.headers;
}
