/// A design system's tooltip on Flutter's [RawTooltip]: shown on keyboard
/// focus, told which side of the control its tip took, and heard once with the
/// control.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/anchor_open.dart';
import 'internal/flutter_portal.dart';
import 'internal/focus_visible.dart';
import 'internal/page_in_use.dart';
import 'internal/placement.dart';

/// Shows the tooltip round it while its child has the keyboard's focus, as
/// it shows while a pointer rests on the child.
///
/// Flutter's [RawTooltip] (and so a `Tooltip`) shows on a pointer's hover
/// and a finger's press; this adds the keyboard's focus
/// (flutter/flutter#196554). Put this as the tooltip's child, round the
/// control: when the control takes keyboard focus (a Tab, not a tap), the
/// tip shows at once; when the focus leaves, the tip it showed goes, and a
/// Tab from one tipped control to the next shows the next one's. Escape hides
/// it (a hovered tip too, from Flutter 3.50), and a tip that shows goes as its
/// control opens a [RawPopover], or as a menu, a dialog or a page opens over the
/// one it is on, on the app's own navigator too where the page has one of its
/// own: pressed by a screen reader, the control has no pointer come down that
/// would hide it.
///
/// Put the [RawTooltip] in a [RawTooltipSemantics], so that a screen reader
/// hears the tip with the control, and a control's own name once.
///
/// ```dart
/// RawTooltip(
///   semanticsTooltip: 'Save the report',
///   tooltipBuilder: (context, animation) => const Text('Save the report'),
///   child: RawTooltipFocusTrigger(child: Focus(child: const Text('Save'))),
/// )
/// ```
///
/// {@category Overlays & routes}
// When ui_core's Flutter floor is a stable release whose RawTooltip shows on
// focus (flutter/flutter#196554), its body can defer to Flutter's; the widget
// stays.
class RawTooltipFocusTrigger extends StatefulWidget {
  /// Shows the tooltip round [child] while [child] has keyboard focus.
  const RawTooltipFocusTrigger({super.key, required this.child});

  /// The control the tooltip describes.
  final Widget child;

  @override
  State<RawTooltipFocusTrigger> createState() => _RawTooltipFocusTriggerState();
}

class _RawTooltipFocusTriggerState extends State<RawTooltipFocusTrigger> {
  // Whether the tip shows because of the focus here: only then does the
  // focus leaving hide it (a pointer may hold it up otherwise).
  bool _shown = false;

  // Whether the control has the focus, as last told.
  bool _focused = false;

  // Whether the control opened a popover that still shows, and whether its page
  // is the one in front of its navigator.
  bool _open = false, _inUse = true;

  // Whether a mouse is over the control.
  bool _over = false;

  // Whether something stands over the pages round this one, and whether the
  // next frame is looked at for it.
  bool _covered = false, _watching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final open = AnchorOpen.of(context);
    final inUse = ModalRoute.isCurrentOf(context) ?? true;
    final opened = open && !_open, covered = !inUse && _inUse;
    _open = open;
    _inUse = inUse;
    if (!opened && !covered) return;
    // An open tip also takes the first Escape from what the control opened.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_open && _inUse) return;
      _dismiss();
    }, debugLabel: 'RawTooltipFocusTrigger.open');
  }

  void _dismiss() {
    if (_shown) _hide();
    RawTooltip.dismissAllToolTips();
  }

  // The pages round this one tell it nothing: while a tip may show, each frame
  // that comes is looked at. It asks for none.
  void _watch() {
    if (_watching || !_over && !_shown) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!mounted) return;
      final covered = isCoveredOutside(context);
      if (covered && !_covered) _dismiss();
      _covered = covered;
      _watch();
    }, debugLabel: 'RawTooltipFocusTrigger.watch');
  }

  // The input, heard while it stands: the keys' focus shows the tip, a
  // pointer's does not.
  final RawFocusHearing _hearing = RawFocusVisible.hold();

  // Flutter 3.47's RawTooltip does not hide on Escape (3.50's does, flutter
  // #192966 and #193192), so this does while the tip it showed shows.
  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_shown) {
      return KeyEventResult.ignored;
    }
    _hide();
    return RawTooltip.dismissAllToolTips()
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _hide() {
    _shown = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
  }

  void _focusChanged(bool focused) {
    _focused = focused;
    if (focused) {
      // Shown once the whole focus change is told: on a Tab from one tipped
      // control to the next, the control gaining the focus hears it first,
      // and the one losing it then dismisses every tip (RawTooltip hides no
      // single one), the next one's with it.
      scheduleMicrotask(_show);
    } else if (_shown) {
      _hide();
      RawTooltip.dismissAllToolTips();
    }
  }

  void _show() {
    // The keys' focus shows the tip; a pointer's does not (a dialog a click
    // opened, its safe action focused; a click on the web, which focuses
    // the node before the press), as for :focus-visible, nor focus given
    // back as a dialog closes.
    if (!mounted ||
        !_focused ||
        _shown ||
        _open ||
        !RawFocusVisible.keyboardArrival) {
      return;
    }
    final tooltip = context.findAncestorStateOfType<RawTooltipState>();
    if (tooltip != null && tooltip.ensureTooltipVisible()) {
      _shown = true;
      _watch();
      FocusManager.instance.addEarlyKeyEventHandler(_escape);
    }
  }

  @override
  void dispose() {
    _hearing.release();
    if (_shown) _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    // Hit where the control is hit, as if nothing stood round it.
    hitTestBehavior: HitTestBehavior.deferToChild,
    onEnter: (_) {
      _over = true;
      _watch();
    },
    onExit: (_) => _over = false,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focusChanged,
      child: widget.child,
    ),
  );
}

/// Says a tooltip with the control it tips, and leaves it out where it only
/// repeats the control's name.
///
/// Put it round the [RawTooltip]. [RawTooltip] says its `semanticsTooltip` on a
/// [Semantics] round the control, and a control with a node of its own (a
/// button, a link) leaves it outside that node: a screen reader hears the tip
/// apart from the control. Here the two are one node, as in a
/// [MergeSemantics].
///
/// An icon button's tooltip is often the button's own name. A screen reader
/// hears a node's name and its tooltip, so it would hear "Save, Save"; here it
/// hears "Save". A tooltip with words of its own ("Copy the link" on "Share")
/// is heard after the name, and one on a control without a name is its name.
///
/// ```dart
/// RawTooltipSemantics(
///   child: RawTooltip(
///     semanticsTooltip: 'Save',
///     tooltipBuilder: (context, animation) => const Text('Save'),
///     child: Semantics(button: true, label: 'Save', child: const Text('S')),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawTooltipSemantics extends SingleChildRenderObjectWidget {
  /// Merges the tooltip [child] with the control under it.
  const RawTooltipSemantics({super.key, required Widget super.child});

  /// Whether a [RawTooltip] is round the widget of [context] alone, with
  /// nothing beside it: false in a card with a tooltip of its own, among the
  /// card's other parts.
  ///
  /// A control that shows its own name as a tooltip asks here, and leaves the
  /// place to one an app put round it, which often says more ("Save, Ctrl S"). Here
  /// `tipped` is the button in the design system's own tooltip.
  ///
  /// ```dart
  /// Widget build(BuildContext context) =>
  ///     RawTooltipSemantics.isRound(context) ? button : tipped;
  /// ```
  static bool isRound(BuildContext context) {
    var found = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      found = widget is RawTooltip;
      return !found &&
          widget is! Overlay &&
          widget is! SlottedMultiChildRenderObjectWidget &&
          widget is! SliverWithKeepAliveWidget &&
          !(widget is MultiChildRenderObjectWidget &&
              widget.children.length > 1);
    });
    return found;
  }

  @override
  RenderMergeSemantics createRenderObject(BuildContext context) =>
      _RenderTooltipSemantics();
}

class _RenderTooltipSemantics extends RenderMergeSemantics {
  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final tooltip = config.tooltip.trim();
    super.assembleSemanticsNode(
      node,
      tooltip.isNotEmpty && _says(tooltip, config, children)
          ? (config.copy()..tooltip = '')
          : config,
      children,
    );
  }

  // Whether the merged node says [words] as its label or as one of the labels
  // in it: its own, or those of the nodes merged into it (a control with a node
  // of its own keeps its label there).
  static bool _says(
    String words,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final labels = <String>[config.label.trim()];
    bool visit(SemanticsNode node) {
      labels.add(node.label.trim());
      node.visitChildren(visit);
      return true;
    }

    children.forEach(visit);
    return labels.contains(words) ||
        labels.where((label) => label.isNotEmpty).join('\n') == words ||
        labels.any((label) => label.split('\n').contains(words));
  }
}

/// Places a [RawTooltip]'s tip as ui_core places a popover, and tells the
/// tip which side of the control it took, for a tail that points at it. A tip
/// that comes while its control's own [RawPopover] is open, a menu or a panel,
/// goes again before it is seen.
///
/// [builder] builds the tooltip with the `positionDelegate` given. Flutter's
/// [RawTooltip] gives its `tooltipBuilder` only the animation, so the tip
/// reads the side with [RawTooltipPlacement.sideOf]: null until the tip has
/// been laid out once, then the side it took, a frame after it moved.
/// Wherever it goes, the tip keeps clear of the screen's edges, the
/// on-screen keyboard and a [RawPopoverPadding].
///
/// ```dart
/// RawTooltipPlacement(
///   builder: (context, positionDelegate) => RawTooltip(
///     semanticsTooltip: 'Save the report',
///     positionDelegate: positionDelegate,
///     tooltipBuilder: (context, animation) =>
///         Text('Save the report, ${RawTooltipPlacement.sideOf(context)}'),
///     child: const Text('Save'),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
// When ui_core's Flutter floor is a stable release whose RawTooltip tells its
// tooltipBuilder where the tip went (no issue filed yet), its body can defer
// to Flutter's; the widget stays.
class RawTooltipPlacement extends StatefulWidget {
  /// Places the tip of the tooltip [builder] builds by [placement].
  const RawTooltipPlacement({
    super.key,
    this.placement = defaultPlacement,
    required this.builder,
  });

  /// Where the tip goes: [defaultPlacement] by default.
  final RawPopoverPlacement placement;

  /// Above the control, centred on it, 4 px from it; below where there are
  /// fewer than 48 px above (two lines of a tip) and more below.
  static const RawPopoverPlacement defaultPlacement = RawPopoverPlacement(
    side: RawPopoverSide.above,
    align: RawPopoverAlign.center,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  /// Builds the [RawTooltip], with `positionDelegate` as its own.
  final Widget Function(
    BuildContext context,
    TooltipPositionDelegate positionDelegate,
  )
  builder;

  /// The side of the control the tip at [context] took, from inside a
  /// [RawTooltipPlacement]'s tooltip: null before it was laid out. [context]
  /// builds again when it changes.
  static RawPopoverSide? sideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TipSide>()?.notifier?.value;

  /// Where the control's middle is, in the coordinates of the tip at [context],
  /// from inside a [RawTooltipPlacement]'s tooltip: null outside one. A tip that
  /// the screen's edge moved aside has it off its own middle.
  ///
  /// Its value is null before the tip was laid out, and is set as it is, before it
  /// is painted. So a `CustomPainter` given it as its `repaint` listenable, which
  /// reads it in `paint`, points an arrow at the control from the first frame on,
  /// as with [RawPopoverInfo.surfaceRect]. A widget can't build from it: paint the
  /// arrow instead.
  static ValueListenable<Offset?>? anchorOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_TipSide>()?.anchor;

  @override
  State<RawTooltipPlacement> createState() => _RawTooltipPlacementState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawPopoverPlacement>(
        'placement',
        placement,
        defaultValue: defaultPlacement,
      ),
    );
  }
}

class _RawTooltipPlacementState extends State<RawTooltipPlacement> {
  final ValueNotifier<RawPopoverSide?> _side = ValueNotifier(null);
  final ValueNotifier<Offset?> _anchor = ValueNotifier(null);
  TextDirection _direction = TextDirection.ltr;
  MediaQueryData? _view;
  EdgeInsets _padding = EdgeInsets.zero;

  // Whether the control opened a popover that still shows.
  bool _open = false;

  @override
  void dispose() {
    _side.dispose();
    _anchor.dispose();
    super.dispose();
  }

  // RawTooltip lays its tip out in the overlay less the on-screen keyboard,
  // and gives [position] the tip's target (the control's centre) and size in
  // the overlay's coordinates.
  Offset _position(TooltipPositionContext tip) {
    final placement = widget.placement;
    final anchor = Rect.fromCenter(
      center: tip.target,
      width: tip.targetSize.width,
      height: tip.targetSize.height,
    );
    final bounds = rawOverlayBounds(
      overlaySize: tip.overlaySize,
      view: _view?.removeViewInsets(removeBottom: true),
      padding: _padding,
      margin: placement.margin,
    );
    final side = rawResolveSide(anchor, bounds, placement, _direction);
    final layout = RawOverlayLayout(
      anchor: anchor,
      bounds: bounds,
      side: side,
      placement: placement,
      textDirection: _direction,
      maxSize: rawOverlayMaxSize(
        anchor,
        bounds,
        side,
        placement.gap,
        _direction,
      ),
    );
    if (_open) {
      // The mouse came before the menu did, and rests on its key.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) RawTooltip.dismissAllToolTips();
      }, debugLabel: 'RawTooltipPlacement.open');
    }
    if (_side.value != side) {
      // Told after the frame that laid it out: the tip builds again then.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _side.value = side;
      }, debugLabel: 'RawTooltipPlacement.side');
      SchedulerBinding.instance.ensureVisualUpdate();
    }
    final at = layout.getPositionForChild(tip.overlaySize, tip.tooltipSize);
    _anchor.value = tip.target - at;
    return at;
  }

  // The overlay's own view (the keyboard and the safe area as it has them),
  // with a dependency.
  MediaQueryData? _overlayView(BuildContext context) {
    final overlay = Overlay.maybeOf(context)?.context;
    final view = overlay?.getElementForInheritedWidgetOfExactType<MediaQuery>();
    if (view == null) return MediaQuery.maybeOf(context);
    context.dependOnInheritedElement(view);
    return (view.widget as MediaQuery).data;
  }

  @override
  Widget build(BuildContext context) {
    _direction = Directionality.of(context);
    _view = _overlayView(context);
    _padding = RawPopoverPadding.of(context);
    _open = AnchorOpen.of(context);
    return _TipSide(
      notifier: _side,
      anchor: _anchor,
      child: FlutterPortal(
        child: Builder(
          builder: (context) => widget.builder(context, _position),
        ),
      ),
    );
  }
}

class _TipSide extends InheritedNotifier<ValueNotifier<RawPopoverSide?>> {
  const _TipSide({
    required super.notifier,
    required this.anchor,
    required super.child,
  });

  final ValueListenable<Offset?> anchor;
}
