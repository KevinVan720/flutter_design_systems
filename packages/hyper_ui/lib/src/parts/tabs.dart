import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One tab of a [HyperTabBar].
///
/// {@category Navigation}
@immutable
class HyperTab {
  /// A tab shown as [label].
  const HyperTab({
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

/// A row of tabs: each has a fine line round it, and the one that is open is a
/// white piece without one.
///
/// Where the tabs are wider than the page they scroll, and the chosen one is
/// brought into view.
///
/// ```dart
/// HyperTabBar(
///   tabs: const [HyperTab(label: 'Tasks'), HyperTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class HyperTabBar extends StatelessWidget {
  /// The [tabs], at [selectedIndex].
  const HyperTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<HyperTab> tabs;

  /// Which is chosen.
  final int selectedIndex;

  /// Called with the tab chosen; null turns them off.
  final ValueChanged<int>? onChanged;

  /// Whether they share the page's width.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Their look over [HyperThemeData.tabStyle]: the levers, the words, the
  /// icons, the padding and the cursor; [HyperStyle.backgroundColor] in
  /// [WidgetState.selected] is the chosen tab's face.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).tabStyle];
    final change = onChanged;
    final own = [
      for (final (i, tab) in tabs.indexed)
        _Tab(
          index: i,
          tab: tab,
          chosen: i == selectedIndex,
          enabled: change != null && tab.enabled,
          layers: layers,
        ),
    ];
    final row = Row(
      spacing: 9,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [for (final tab in own) expand ? Expanded(child: tab) : tab],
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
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
          ? const Duration(milliseconds: 350)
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
          curve: Curves.easeOutCubic,
        );
      });

  @override
  Widget build(BuildContext context) => widget.child;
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
  final HyperTab tab;
  final bool chosen, enabled;
  final List<HyperStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: HyperPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = HyperPart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        chosen
            ? part.theme.textTheme.control.copyWith(
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation.weight(620)],
              )
            : part.theme.textTheme.control,
        part.ink(chosen ? c.ink : c.inkMuted),
      );
      return HyperPressable(
        child: HyperSurface(
          states: part.states,
          feel: part.feel,
          face: part.face(
            HyperFace(
              fill: chosen ? c.card : c.card.withValues(alpha: 0),
              radius: 12,
              smooth: HyperFace.soft,
              edge: c.rule,
              edgeWidth: chosen ? 0 : 1,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height(42)),
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(horizontal: 16)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: HyperWords(
                  style: style,
                  iconSize: 18,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab.icon case final icon?) ...[
                        icon,
                        const SizedBox(width: 6),
                      ],
                      Flexible(child: Text(tab.label)),
                      if (tab.badge case final badge?) ...[
                        const SizedBox(width: 6),
                        Text(
                          badge,
                          style: part.theme.textTheme.secondary.copyWith(
                            color: part.isDisabled ? c.inkOff : c.inkFaint,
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
