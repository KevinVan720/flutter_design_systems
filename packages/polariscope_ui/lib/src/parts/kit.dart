import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Knows the states of the buttons in a group, such as a
/// [PolariscopeToggleGroup]. They come one frame later, as each button builds
/// by itself.
mixin KeyStates<T extends StatefulWidget> on State<T> {
  final Map<int, Set<WidgetState>> _seen = <int, Set<WidgetState>>{};
  final Map<int, Set<WidgetState>> _shown = <int, Set<WidgetState>>{};
  bool _queued = false;

  /// The index of the button with the keyboard focus.
  int? get focusedKey => _first(WidgetState.focused);

  /// The index of the button that is pressed.
  int? get pressedKey => _first(WidgetState.pressed);

  /// The index of the button under the mouse.
  int? get hoveredKey => _first(WidgetState.hovered);

  /// The index of the button whose menu is open.
  int? get openKey => _first(WidgetState.selected);

  int? _first(WidgetState s) {
    for (final e in _shown.entries) {
      if (e.value.contains(s) && !e.value.contains(WidgetState.disabled)) {
        return e.key;
      }
    }
    return null;
  }

  /// Tells the group the [states] of the button at [index].
  void reportKey(int index, Set<WidgetState> states) {
    _seen[index] = {
      for (final s in states)
        if (s == WidgetState.focused ||
            s == WidgetState.hovered ||
            s == WidgetState.pressed ||
            s == WidgetState.selected ||
            s == WidgetState.disabled)
          s,
    };
    if (_queued) return;
    _queued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      if (!_same(_seen, _shown)) {
        setState(() {
          _shown
            ..clear()
            ..addAll({
              for (final e in _seen.entries) e.key: {...e.value},
            });
        });
      }
    });
  }

  /// Forgets the buttons from [count] on.
  void trimKeys(int count) {
    _seen.removeWhere((k, _) => k >= count);
    _shown.removeWhere((k, _) => k >= count);
  }

  static bool _same(
    Map<int, Set<WidgetState>> a,
    Map<int, Set<WidgetState>> b,
  ) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final o = b[e.key];
      if (o == null || o.length != e.value.length || !o.containsAll(e.value)) {
        return false;
      }
    }
    return true;
  }
}

/// A label over several controls, such as checkboxes, with a help text or an
/// error below them.
class Fieldset extends StatelessWidget {
  /// A label over the controls in [child].
  const Fieldset({
    super.key,
    required this.child,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  });

  /// The controls.
  final Widget child;

  /// The label above them.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// What is wrong, below them. All the controls then show an error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    mergeSemantics: false,
    builder: (context, parts) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final label = parts.label;
      final message = parts.error ?? parts.helper;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.small.copyWith(
                  color: parts.enabled ? c.inkSoft : c.inkFaint,
                  fontVariations: const [FontVariation.weight(560)],
                ),
                child: label,
              ),
            ),
          parts.control,
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (parts.error != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: PolariscopeIcon(
                        PolariscopeIcons.error,
                        size: 16,
                        color: c.danger,
                      ),
                    ),
                    const Gap(6),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.small.copyWith(
                        color: parts.error != null ? c.danger : c.inkSoft,
                      ),
                      child: message,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
    child: child,
  );
}

/// Tells [onRect] where [child] is on its component while [active] is true,
/// such as for the row that has the focus.
class SurfaceRect extends SingleChildRenderObjectWidget {
  /// Tells [onRect] where [child] is.
  const SurfaceRect({
    super.key,
    required this.active,
    required this.onRect,
    super.child,
  });

  /// Whether it tells it.
  final bool active;

  /// Called with the place, and with null when [active] becomes false.
  final ValueChanged<Rect?> onRect;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderSurfaceRect(active, onRect);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSurfaceRect renderObject,
  ) {
    renderObject
      ..active = active
      ..onRect = onRect;
  }
}

/// The render object of a [SurfaceRect].
class RenderSurfaceRect extends RenderProxyBox {
  /// Tells [onRect] where it is.
  RenderSurfaceRect(this._active, this.onRect);

  bool _active;

  /// Whether it tells it.
  set active(bool value) {
    if (value == _active) return;
    _active = value;
    markNeedsPaint();
  }

  /// Called with the place.
  ValueChanged<Rect?> onRect;
  Rect? _sent;

  void _send(Rect? rect) {
    if (rect == _sent) return;
    _sent = rect;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _sent == rect) onRect(rect);
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!_active) {
      _send(null);
      return;
    }
    var node = parent;
    while (node != null && node is! RenderPolariscopeSurface) {
      node = node.parent;
    }
    if (node is! RenderPolariscopeSurface) return;
    _send(MatrixUtils.transformRect(getTransformTo(node), Offset.zero & size));
  }
}

/// A small round button inside a field, such as the one that clears it.
class FieldKey extends StatelessWidget {
  /// A button with [icon] in [states].
  const FieldKey({
    super.key,
    required this.icon,
    required this.states,
    this.selected = false,
  });

  /// The icon.
  final Widget icon;

  /// The current states.
  final Set<WidgetState> states;

  /// Whether what it stands for is on.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final off = disabledIn(states);
    const d = 30.0;
    return SizedBox(
      width: d,
      height: 22,
      child: OverflowBox(
        maxHeight: d,
        minHeight: d,
        child: Moulding(
          // No annealed outline when off: a key that is clear at rest
          // stays clear when it cannot be pressed; its glyph fades.
          mould: Mould(
            ground: groundOf(context),
            radius: roundEnd(PolariscopeTheme.of(context), d / 2),
            residual: 0,
            // Clear at rest: drawn under a load or the focus tint.
            clear: true,
          ),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !off,
          core: 8,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                color: off
                    ? c.annealedInk
                    : selected
                    ? c.ink
                    : c.inkSoft,
                size: 18,
                // A mark in a key of fixed size, as an icon button's.
                applyTextScaling: false,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}

/// A line to type into, for a field that draws its own box.
class PaneText extends StatelessWidget {
  /// A line for the text of [controller].
  const PaneText({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.textAlign = TextAlign.start,
    this.semanticLabel,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it can be used.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType keyboardType;

  /// Changes or refuses what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the user has finished.
  final VoidCallback? onEditingComplete;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The alignment of the text.
  final TextAlign textAlign;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget field = RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      enabled: enabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      textAlign: textAlign,
      style: theme.textTheme.body.copyWith(
        color: enabled ? c.ink : c.annealedInk,
      ),
      cursorColor: c.ink,
      cursorErrorColor: c.danger,
      selectionColor: c.ink.withValues(alpha: 0.22),
      builder: (context, f) => ReliefEditable(
        child: RawTextFieldHint(
          field: f,
          hint: ReliefText(
            f.hintText ?? '',
            style: TextStyle(color: c.inkSoft),
          ),
        ),
      ),
    );
    if (semanticLabel != null) {
      field = Semantics(label: semanticLabel, child: field);
    }
    return field;
  }
}

/// [child] with a width of at least [minWidth]. In a narrower space it scrolls
/// sideways and has a scroll bar.
class AtLeastWide extends StatefulWidget {
  /// [child] with a width of at least [minWidth].
  const AtLeastWide({
    super.key,
    required this.minWidth,
    required this.child,
    this.overhang = 0,
  });

  /// The least width of [child].
  final double minWidth;

  /// The space around [child] while it scrolls.
  final double overhang;

  /// The widget.
  final Widget child;

  @override
  State<AtLeastWide> createState() => _AtLeastWideState();
}

class _AtLeastWideState extends State<AtLeastWide> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth >= widget.minWidth) return widget.child;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: EdgeInsets.all(widget.overhang),
              child: SizedBox(width: widget.minWidth, child: widget.child),
            ),
          ),
          const Gap(4),
          _SideThumb(
            controller: _scroll,
            fraction: box.maxWidth / (widget.minWidth + 2 * widget.overhang),
          ),
        ],
      );
    },
  );
}

/// The scroll bar of an [AtLeastWide].
class _SideThumb extends StatelessWidget {
  const _SideThumb({required this.controller, required this.fraction});

  final ScrollController controller;

  /// The share of the width that shows.
  final double fraction;

  static const _thick = 12.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _thick,
      child: LayoutBuilder(
        builder: (context, box) {
          final length = math.max(36.0, box.maxWidth * fraction);
          final travel = box.maxWidth - length;
          return ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final max =
                  controller.hasClients &&
                      controller.position.hasContentDimensions
                  ? controller.position.maxScrollExtent
                  : 0.0;
              final t = max == 0
                  ? 0.0
                  : (controller.offset / max).clamp(0.0, 1.0);
              final rtl = Directionality.of(context) == TextDirection.rtl;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) {
                  if (max == 0 || travel <= 0) return;
                  final by = d.delta.dx / travel * max;
                  controller.jumpTo(
                    (controller.offset + (rtl ? -by : by)).clamp(0.0, max),
                  );
                },
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: travel * t,
                      top: 0,
                      bottom: 0,
                      width: length,
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Moulding(
                          mould: Mould(
                            ground: groundOf(context),
                            radius: _thick / 2,
                          ),
                          core: 6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

/// The plastic of a card around [child].
Widget plateFace(
  BuildContext context, {
  required Object kind,
  required Widget child,
  PolariscopeBands? bands,
  bool focused = false,
}) {
  final theme = PolariscopeTheme.of(context);
  return Moulding(
    kind: kind,
    mould: Mould(
      ground: theme.colors.plate,
      radius: theme.shapes.plate,
      plate: true,
      bands: bands,
    ),
    focused: focused,
    child: DefaultTextStyle.merge(
      style: TextStyle(color: theme.colors.ink),
      child: AppContent(child: child),
    ),
  );
}

/// [face] with clear plastic around its letters while its item has the keyboard
/// focus.
Widget focusedItemFace(BuildContext context, bool focused, Widget face) =>
    focused
    ? Relief(
        ground: Moulding.focusedItemGround(context, groundOf(context)),
        child: face,
      )
    : face;

/// Builds a widget with whether a pointer is down on it. It knows that at once,
/// also inside a scroll view.
class PointerHeld extends StatefulWidget {
  /// Builds [builder].
  const PointerHeld({super.key, required this.builder, this.enabled = true});

  /// Builds the widget.
  final Widget Function(BuildContext context, bool held) builder;

  /// Whether pointers count.
  final bool enabled;

  @override
  State<PointerHeld> createState() => _PointerHeldState();
}

class _PointerHeldState extends State<PointerHeld> {
  final Set<int> _down = {};

  void _set(int pointer, bool down) {
    final was = _down.isNotEmpty;
    down ? _down.add(pointer) : _down.remove(pointer);
    if (was != _down.isNotEmpty) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled ? (e) => _set(e.pointer, true) : null,
    onPointerUp: (e) => _set(e.pointer, false),
    onPointerCancel: (e) => _set(e.pointer, false),
    child: widget.builder(context, widget.enabled && _down.isNotEmpty),
  );
}
