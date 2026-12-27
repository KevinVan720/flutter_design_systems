import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One place of an [AntTabBar].
///
/// {@category Navigation}
@immutable
class AntTabBarItem {
  /// The place [label] with its [icon].
  const AntTabBarItem({
    required this.label,
    this.icon,
    this.activeIcon,
    this.badge,
    this.semanticLabel,
    this.enabled = true,
  });

  /// Its name.
  final String label;

  /// Its icon over the name.
  final Widget? icon;

  /// The icon while it shows; [icon] when null.
  final Widget? activeIcon;

  /// What stands on the icon's corner, usually an [AntBadge].
  final Widget? badge;

  /// What a screen reader calls it, with what the [badge] says: "Today, 3
  /// questions". The badge and the [label] when null.
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// The places of an app at a phone's foot: an icon over a small name each, the
/// one that shows in the main colour.
///
/// It keeps clear of the window's foot. On a computer take an [AntMenu].
///
/// ```dart
/// AntTabBar(
///   items: const [
///     AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
///     AntTabBarItem(label: 'Time', icon: AntIcon(AntIcons.clockCircleOutlined)),
///   ],
///   selectedIndex: place,
///   onChanged: (index) => setState(() => place = index),
/// )
/// ```
///
/// {@category Navigation}
class AntTabBar extends StatelessWidget {
  /// A bar of [items] at [selectedIndex].
  const AntTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.line = true,
    this.semanticLabel,
    this.style,
  });

  /// The places, in order.
  final List<AntTabBarItem> items;

  /// Which one shows.
  final int selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onChanged;

  /// Whether a line is over it.
  final bool line;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [AntThemeData.tabBarStyle]: the ground, the line over it, the
  /// names and the icons.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).tabBarStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: part.look.backgroundColor ?? c.container,
        border: line
            ? Border(top: BorderSide(color: part.look.sideColor ?? c.border))
            : null,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: RawTabGroup<int>(
            groupValue: selectedIndex,
            onChanged: onChanged,
            orientation: Axis.horizontal,
            semanticLabel: semanticLabel,
            child: Row(
              children: [
                for (final (i, item) in items.indexed)
                  Expanded(
                    child: RawTabGroupTab<int>(
                      value: i,
                      enabled: onChanged != null && item.enabled,
                      mouseCursor: AntPart.cursor(
                        layers,
                        enabled: onChanged != null && item.enabled,
                      ),
                      builder: (context, states, _) => _place(
                        AntPart(
                          context,
                          [antInnerStyle(layers)],
                          {
                            ...states,
                            if (i == selectedIndex) WidgetState.selected,
                          },
                        ),
                        item,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _place(AntPart part, AntTabBarItem item) {
    final c = part.colors;
    final ink = part.ink(
      part.isDisabled
          ? c.textQuaternary
          : part.isSelected
          ? c.primary.base
          : part.isHovered
          ? c.text
          : c.textSecondary,
    );
    final sign = part.isSelected ? item.activeIcon ?? item.icon : item.icon;
    final small = part.type.small;
    // A name of 10 on a phone does not grow past the bar: a long press on it
    // shows it large, as the platforms' own bars do.
    final scaler = MediaQuery.textScalerOf(part.context)
        .clamp(maxScaleFactor: 1.5);
    final said = item.semanticLabel;
    final face = part.surface(
      AntFace(
        fill: c.container.withValues(alpha: 0),
        radius: part.corners.base,
        focusGap: -3,
      ),
      child: Padding(
        // Larger names take the room beside them.
        padding: EdgeInsets.symmetric(
          horizontal: scaler.scale(8) > 8 ? 2 : 8,
          vertical: 4,
        ),
        child: MediaQuery(
          data: MediaQuery.of(part.context).copyWith(textScaler: scaler),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (sign != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: part.look.iconSize ?? 24,
                        color: part.iconInk(ink),
                        applyTextScaling: false,
                      ),
                      child: sign,
                    ),
                    if (item.badge case final badge?)
                      PositionedDirectional(
                        top: 6,
                        end: 0,
                        child: FractionalTranslation(
                          translation: Offset(
                            part.direction == TextDirection.ltr ? 0.5 : -0.5,
                            -0.5,
                          ),
                          child: badge,
                        ),
                      ),
                  ],
                ),
              Padding(
                padding: EdgeInsets.only(top: sign == null ? 0 : 2),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: part.text(
                    part.isMobile
                        ? small.copyWith(
                            fontSize: small.fontSize! * 10 / 13,
                            height: 1.5,
                          )
                        : small,
                    ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return said == null
        ? face
        : Semantics(label: said, excludeSemantics: true, child: face);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
