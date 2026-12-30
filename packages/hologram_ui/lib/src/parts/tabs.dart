import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Tabs on a line, with a light behind the selected one that moves to the next.
///
/// The arrow keys move between the tabs.
///
/// ```dart
/// HologramTabs(tabs: const [Text('Today'), Text('Week'), Text('Month')], selectedIndex: span, onChanged: (i) => setState(() => span = i))
/// ```
///
/// {@category Parts}
class HologramTabs extends StatefulWidget {
  /// The [tabs], with [selectedIndex] selected.
  const HologramTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.isScrollable = false,
    this.semanticLabel,
    this.style,
  });

  /// The labels. A screen reader reads those that are a `Text`.
  final List<Widget> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the new tab; null disables the tabs.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs are as wide as their labels and scroll, instead of
  /// sharing the width.
  final bool isScrollable;

  /// What a screen reader calls the tabs.
  final String? semanticLabel;

  /// Their style, over [HologramThemeData.tabsStyle].
  ///
  /// Uses `sideColor` for the line and the light, `textStyle`, `padding` and
  /// `mouseCursor`.
  final RawStyle? style;

  @override
  State<HologramTabs> createState() => _HologramTabsState();
}

class _HologramTabsState extends State<HologramTabs>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  void _changed() {
    if (_controller.index != widget.selectedIndex) {
      widget.onChanged?.call(_controller.index);
    }
  }

  @override
  void didUpdateWidget(HologramTabs old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) {
      _controller
        ..removeListener(_changed)
        ..dispose();
      _controller = _make()..addListener(_changed);
    } else if (_controller.index != widget.selectedIndex) {
      if (RawMotionScope.of(context) == RawMotionMode.off) {
        _controller.index = widget.selectedIndex;
      } else {
        _controller.animateTo(widget.selectedIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  static String? _words(Widget w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.tabsStyle];
    final enabled = widget.onChanged != null;
    final rest = RawStyleOf(layers, const {});
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: rest.sideColor ?? c.rule)),
      ),
      child: RawTabBar(
        controller: _controller,
        isScrollable: widget.isScrollable,
        semanticLabel: widget.semanticLabel,
        mouseCursor: hologramCursor(layers),
        tabs: [
          for (final t in widget.tabs)
            RawTab(label: _words(t) ?? '', labelWidget: t, enabled: enabled),
        ],
        indicatorBuilder: (context, details) {
          final look = RawStyleOf(layers, details.states);
          return HologramSurface(
            kind: HologramSurfaceKind.tab,
            states: {WidgetState.selected, if (!enabled) WidgetState.disabled},
            color: look.sideColor,
            effects: look.effects,
            radius: hologramCorner(theme, 8),
          );
        },
        tabBuilder: (context, tab, details) {
          final look = RawStyleOf(layers, details.states);
          final chosen = details.selection;
          final words = Color.lerp(c.inkMuted, c.ink, chosen)!;
          // A press and focus light the tab itself, a mouse only its words;
          // the chosen light is the indicator's.
          final states = details.states.difference(const {
            WidgetState.selected,
            WidgetState.hovered,
          });
          return RawTapTargetPadding(
            child: HologramSurface(
              kind: HologramSurfaceKind.quiet,
              states: states,
              color: look.sideColor,
              effects: look.effects,
              radius: hologramCorner(theme, 8),
              child: RawControlBox(
                minHeight: theme.density.height(44),
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      theme.density.padding(
                        const EdgeInsets.symmetric(horizontal: 16),
                      ),
                  child: HologramLabel(
                    label: tab.labelWidget ?? Text(tab.label),
                    icon: tab.icon,
                    color: hologramWords(theme, details.states, words),
                    style: theme.textTheme.label.merge(look.textStyle),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
