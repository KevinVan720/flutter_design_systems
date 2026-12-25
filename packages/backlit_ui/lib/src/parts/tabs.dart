import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';

/// One tab of a [BacklitTabBar].
///
/// {@category Navigation}
@immutable
class BacklitTab {
  /// A tab shown as [label].
  const BacklitTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// Its words.
  final String label;

  /// An icon before them.
  final Widget? icon;

  /// A short count or word after them.
  final String? badge;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A row of tabs: the chosen one lies on a raised panel with a lamp behind it,
/// which glides to the next.
///
/// Where the tabs are wider than the page they scroll, and the chosen one is
/// brought into view.
///
/// ```dart
/// BacklitTabBar(
///   tabs: const [BacklitTab(label: 'Tasks'), BacklitTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class BacklitTabBar extends StatelessWidget {
  /// The [tabs], at [selectedIndex].
  const BacklitTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<BacklitTab> tabs;

  /// Which is chosen.
  final int selectedIndex;

  /// Called with the tab chosen; null turns them off.
  final ValueChanged<int>? onChanged;

  /// Whether they share the page's width.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Their look over [BacklitThemeData.tabStyle]: the light, the words, the
  /// icons, the padding and the cursor; [BacklitStyle.backgroundColor] in
  /// [WidgetState.selected] is the chosen tab's panel.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).tabStyle];
    final change = onChanged;
    final row = BacklitLampRow(
      index: selectedIndex,
      expand: expand,
      gap: 4,
      lamp: backlitChosenPanel(context, layers),
      children: [
        for (final (i, tab) in tabs.indexed)
          _Tab(
            index: i,
            tab: tab,
            chosen: i == selectedIndex,
            enabled: change != null && tab.enabled,
            layers: layers,
          ),
      ],
    );
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      semanticLabel: semanticLabel,
      child: expand
          ? row
          : ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _InView(index: selectedIndex, child: row),
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('tabs', tabs.length))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// Keeps the chosen tab in the middle of a row that is wider than its place, as
// far as the row's ends let it.
class _InView extends StatefulWidget {
  const _InView({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    _bring(Duration.zero);
  }

  @override
  void didUpdateWidget(_InView old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _bring(
      RawMotionScope.of(context) == RawMotionMode.full
          ? const Duration(milliseconds: 230)
          : Duration.zero,
    );
  }

  void _bring(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Element? chosen;
        void find(Element element) {
          if (element.widget case _Tab(chosen: true)) {
            chosen = element;
          } else {
            element.visitChildren(find);
          }
        }

        context.visitChildElements(find);
        final tab = chosen?.findRenderObject();
        if (tab == null) return;
        Scrollable.of(context).position.ensureVisible(
          tab,
          alignment: 0.5,
          duration: duration,
          curve: const Cubic(0.2, 0.7, 0.2, 1),
        );
      });

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The lamp behind the place that is open.
const BacklitLamp backlitPlaceLamp = BacklitLamp(power: 0.34, gap: 9);

/// The lit panel under what is chosen in a row or a column of places.
Widget backlitChosenPanel(
  BuildContext context,
  List<BacklitStyle?> layers, {
  double radius = backlitRound,
  BacklitLamp lamp = backlitPlaceLamp,
}) {
  final part = BacklitPart(context, layers, const {WidgetState.selected});
  return BacklitSurface(
    face: part.face(
      BacklitFace(
        fill: part.colors.raised,
        radius: radius,
        touch: 0,
        lamp: part.isPlain ? null : lamp,
      ),
    ),
    effects: part.effects,
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.layers,
  });

  final int index;
  final BacklitTab tab;
  final bool chosen, enabled;
  final List<BacklitStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: BacklitPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = BacklitPart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        part.theme.textTheme.label,
        part.ink(chosen || part.isOver ? c.ink : c.inkMuted),
      );
      // The chosen tab has the lit panel under it: it shows none of its own.
      final shown = !chosen && (part.isOver || part.isFocused);
      return BacklitPressable(
        child: BacklitSurface(
          states: part.states,
          effects: part.effects,
          face: BacklitFace(
            fill: (part.isPlain && part.isPressed ? part.raised : c.panel)
                .withValues(alpha: shown ? 1 : 0),
            radius: backlitRound,
            touch: chosen ? 0 : 1,
            line: part.isFocused ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height),
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(horizontal: 18)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: BacklitWords(
                  style: style,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab.icon case final icon?) ...[
                        icon,
                        const SizedBox(width: 8),
                      ],
                      Flexible(child: Text(tab.label)),
                      if (tab.badge case final badge?) ...[
                        const SizedBox(width: 7),
                        Text(
                          badge,
                          style: part.theme.textTheme.secondary.copyWith(
                            color: part.isDisabled ? c.inkOff : c.inkMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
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
