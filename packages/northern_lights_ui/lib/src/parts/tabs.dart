import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';

/// One tab of an [AuroraTabBar].
///
/// {@category Navigation}
@immutable
class AuroraTab {
  /// A tab shown as [label].
  const AuroraTab({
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

/// A row of tabs: the chosen one lies on a grey piece lit from below, which
/// glides to the next.
///
/// Where the tabs are wider than the page they scroll, and the chosen one is
/// brought into view.
///
/// ```dart
/// AuroraTabBar(
///   tabs: const [AuroraTab(label: 'Tasks'), AuroraTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class AuroraTabBar extends StatelessWidget {
  /// The [tabs], at [selectedIndex].
  const AuroraTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<AuroraTab> tabs;

  /// Which is chosen.
  final int selectedIndex;

  /// Called with the tab chosen; null turns them off.
  final ValueChanged<int>? onChanged;

  /// Whether they share the page's width.
  final bool expand;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// Their look over [AuroraThemeData.tabStyle]: the light, the words, the
  /// icons, the padding and the cursor; [AuroraStyle.backgroundColor] in
  /// [WidgetState.selected] is the chosen tab's face.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).tabStyle];
    final change = onChanged;
    final row = AuroraLampRow(
      index: selectedIndex,
      expand: expand,
      gap: 2,
      lamp: auroraLamp(context, layers),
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
      child: expand ? row : _Strip(index: selectedIndex, child: row),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// Scrolls a row that is wider than its place and keeps the chosen tab in the
// middle of it, as far as the row's ends let it.
class _Strip extends StatefulWidget {
  const _Strip({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final ScrollController _scroll = ScrollController();
  double? _room;

  @override
  void initState() {
    super.initState();
    _bring(Duration.zero);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // A window made narrower takes the chosen tab out of view.
  bool _measured(ScrollMetricsNotification notification) {
    final room = notification.metrics.viewportDimension;
    if (_room != null && _room != room) _bring(Duration.zero);
    _room = room;
    return false;
  }

  @override
  void didUpdateWidget(_Strip old) {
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
        if (!mounted || !_scroll.hasClients) return;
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
        _scroll.position.ensureVisible(
          tab,
          alignment: 0.5,
          duration: duration,
          curve: const Cubic(0.2, 0.7, 0.2, 1),
        );
      });

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _measured,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: widget.child,
          ),
        ),
      );
}

/// The lit piece under what is chosen in a row or a column of places; without
/// the [rim] of the style where they lie on a box that has it.
Widget auroraLamp(
  BuildContext context,
  List<AuroraStyle?> layers, {
  double radius = 11,
  Color? fill,
  AuroraFlare flare = const AuroraFlare(
    strength: 0.62,
    width: 0.34,
    height: 15,
  ),
  bool rim = true,
}) {
  final part = AuroraPart(context, layers, const {WidgetState.selected});
  final c = part.colors;
  return AuroraSurface(
    face: part.face(
      AuroraFace(
        fill: part.isPlain ? c.chosen : fill ?? c.raised,
        radius: radius,
        reach: 0,
        flare: part.isPlain ? null : flare,
      ),
      rim: rim,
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
  final AuroraTab tab;
  final bool chosen, enabled;
  final List<AuroraStyle?> layers;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: AuroraPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = AuroraPart(context, layers, {
        ...given,
        if (chosen) WidgetState.selected,
      });
      final c = part.colors;
      final style = part.text(
        part.theme.textTheme.label,
        part.ink(chosen || part.isOver ? c.ink : c.inkMuted),
      );
      // The chosen tab has the lit piece under it: it shows no face of its
      // own.
      final shown =
          !chosen && !part.isDisabled && (part.isPressed || part.isFocused);
      return AuroraPressable(
        child: AuroraSurface(
          states: part.still,
          effects: part.effects,
          face: AuroraFace(
            fill: c.piece.withValues(alpha: shown ? 1 : 0),
            hairline: 0.05,
            radius: 11,
            reach: chosen ? 0 : 1,
            line: part.isFocused ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height),
            child: Padding(
              padding: part.padding(const EdgeInsets.symmetric(horizontal: 14)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: AuroraWords(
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
