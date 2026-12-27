import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../parts/corners.dart';
import '../../parts/key_focus.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../menu/menu.dart';

/// A list a reader puts in order (the order to visit offices, the
/// documents to send first): [items] on a card, rules between them, each
/// with a grip at its end.
///
/// A row moves by its grip: drag it. A press on the grip, or Enter or Space,
/// opens a small menu for whoever can't drag, "Move up" and "Move down"; Alt
/// with Up or Down on the grip moves the row at once; and a finger held on a
/// row lifts it. A pointer over the grip darkens it, a keyboard focus lays it
/// on the yellow plate over the text colour bar, and the row being dragged
/// stands on a text-coloured edge. A screen reader hears where it landed
/// ("Proof of address, 2 of 4"). ui_core's [RawReorderableList], Civic's
/// painting.
///
/// Reads [CivicStyle]'s fill (the card), foreground (the grip, by state)
/// and corners (or shape, the card's): its `style:`, then [CivicThemeData.reorderableListStyle].
///
/// ```dart
/// CivicReorderableList<String>(
///   items: documents,
///   labelOf: (d) => d,
///   onReorder: (from, to) => setState(() {
///     documents.insert(to, documents.removeAt(from));
///   }),
/// )
/// ```
class CivicReorderableList<T extends Object> extends StatefulWidget {
  /// [items] in the reader's order.
  const CivicReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.moveUpLabel,
    this.moveDownLabel,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called with an item's place `from` and its new place `to` (counted
  /// after it left).
  final void Function(int from, int to) onReorder;

  /// An item's words, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// An item's row content; null: its text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// An item's identity; null: the item.
  final Object Function(T item)? keyOf;

  /// The menu's words for moving an item up one.
  ///
  /// Null says "Move up" in English, Flutter's `reorderItemUp` in another language.
  final String? moveUpLabel;

  /// The menu's words for moving an item down one.
  ///
  /// Null says "Move down" in English, Flutter's `reorderItemDown` in another language.
  final String? moveDownLabel;

  /// Overrides for this list's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CivicStyle? style;

  @override
  State<CivicReorderableList<T>> createState() =>
      _CivicReorderableListState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicReorderableListState<T extends Object>
    extends State<CivicReorderableList<T>> {
  // The item a grip's menu has just moved. The row is built anew in its new
  // place, so its new grip takes the focus the menu gave back to the old one.
  Object? _moved;

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  void _move(T item, VoidCallback move) {
    _moved = _keyOf(item);
    move();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _moved = null)
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([widget.style, t.reorderableListStyle], const {});
    final moves = WidgetsLocalizations.of(context);
    final up =
        widget.moveUpLabel ??
        civicLocalizedText(context, 'Move up', moves.reorderItemUp);
    final down =
        widget.moveDownLabel ??
        civicLocalizedText(context, 'Move down', moves.reorderItemDown);
    final room =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: CivicSpacing.s12);
    return civicSized(
      so,
      ClipPath.shape(
        shape: civicShape(t, so, RawCorner.medium),
        child: ColoredBox(
          color: so.backgroundColor ?? t.background,
          child: RawReorderableList<T>(
            items: widget.items,
            onReorder: widget.onReorder,
            labelOf: widget.labelOf,
            keyOf: widget.keyOf,
            shrinkWrap: true,
            proxyDecorator: (child, index, animation) => DecoratedBox(
              // The row in the reader's hand stands on an ink edge.
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.fromBorderSide(
                  so.side ??
                      BorderSide(
                        color: t.textPrimary,
                        width: CivicMetrics.edge,
                      ),
                ),
              ),
              child: ColoredBox(
                color: so.backgroundColor ?? t.background,
                child: child,
              ),
            ),
            itemBuilder: (context, item, reorder) {
              final label = widget.labelOf(item);
              final moveUp = reorder.moveUp, moveDown = reorder.moveDown;
              return DecoratedBox(
                decoration: BoxDecoration(
                  border: reorder.index == 0
                      ? null
                      : Border(top: BorderSide(color: t.hairline)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: CivicSpacing.s16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: room,
                          child:
                              widget.itemBuilder?.call(context, item) ??
                              Text(
                                label,
                                style: text.body
                                    .merge(so.textStyle)
                                    .copyWith(color: t.textPrimary),
                              ),
                        ),
                      ),
                      CivicMenu<VoidCallback>(
                        semanticLabel: label,
                        align: RawPopoverAlign.end,
                        items: [
                          CivicMenuItem(
                            value: () => _move(item, moveUp!),
                            label: up,
                            enabled: moveUp != null,
                          ),
                          CivicMenuItem(
                            value: () => _move(item, moveDown!),
                            label: down,
                            enabled: moveDown != null,
                          ),
                        ],
                        onSelected: (move) => move(),
                        builder: (context, menu) => Actions(
                          actions: {
                            ActivateIntent: CallbackAction<ActivateIntent>(
                              onInvoke: (_) => menu.toggle(),
                            ),
                            ButtonActivateIntent:
                                CallbackAction<ButtonActivateIntent>(
                                  onInvoke: (_) => menu.toggle(),
                                ),
                          },
                          // A stop of its own for a screen reader, the focus
                          // with it, or it would merge with the row's words.
                          child: Semantics(
                            container: true,
                            child: reorder.handle(
                              _Grip(
                                label: label,
                                style: widget.style,
                                isOpen: menu.isOpen,
                                takesFocus: _moved == _keyOf(item),
                                onPressed: menu.toggle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The drag grip: six squares on a 48 by 48 target, dark under a pointer and
/// while its menu is open, on the yellow plate while the keyboard is on it.
class _Grip extends StatefulWidget {
  const _Grip({
    required this.label,
    required this.style,
    required this.isOpen,
    required this.takesFocus,
    required this.onPressed,
  });

  final String label;
  final CivicStyle? style;

  /// Whether its menu is open.
  final bool isOpen;

  /// Whether it takes the focus as it is built, its row just moved.
  final bool takesFocus;

  /// Opens and closes its menu.
  final VoidCallback onPressed;

  @override
  State<_Grip> createState() => _GripState();
}

class _GripState extends State<_Grip> {
  bool _over = false;

  @override
  void initState() {
    super.initState();
    if (!widget.takesFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Focus.of(context).requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final dark = _over || widget.isOpen;
    // The plate shows while the keyboard is in use: the grip a reader
    // tabbed to unlights when they take up the pointer.
    return CivicKeyFocus(
      node: Focus.of(context),
      builder: (context, focused) {
        final states = {
          if (dark) WidgetState.hovered,
          if (focused) WidgetState.focused,
        };
        final so = RawStyleOf([widget.style, t.reorderableListStyle], states);
        return Semantics(
          button: true,
          expanded: widget.isOpen,
          label: widget.label,
          hint: CivicLocalizations.of(context).reorderGripHint,
          onTap: widget.onPressed,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.onPressed,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              onEnter: (_) => setState(() => _over = true),
              onExit: (_) => setState(() => _over = false),
              child: CivicSpringValue(
                value: dark ? 1 : 0,
                role: CivicMotionRole.press,
                builder: (context, over, _) => CivicSpringValue(
                  value: focused ? 1 : 0,
                  role: CivicMotionRole.focus,
                  effects: true,
                  builder: (context, focus, _) => SizedBox.square(
                    dimension: t.controlHeight,
                    child: Center(
                      child: CustomPaint(
                        painter: CivicSurfacePainter(
                          fill: t.focus.withValues(alpha: 0),
                          edgeColor: t.onFocus,
                          edgeHeight: 0,
                          press: 0,
                          focus: focus,
                          focusColor: t.focus,
                          barColor: t.focusBar,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            CivicSpacing.s8,
                            CivicSpacing.s8,
                            CivicSpacing.s8,
                            CivicSpacing.s12,
                          ),
                          child: CustomPaint(
                            size: const Size(12, 16),
                            painter: _Dots(
                              Color.lerp(
                                Color.lerp(
                                  so.foregroundColor ?? t.textSecondary,
                                  t.textPrimary,
                                  over,
                                ),
                                t.onFocus,
                                focus,
                              )!,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (final x in const [0.0, 8.0]) {
      for (final y in const [0.0, 6.0, 12.0]) {
        canvas.drawRect(Rect.fromLTWH(x, y, 4, 4), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}
