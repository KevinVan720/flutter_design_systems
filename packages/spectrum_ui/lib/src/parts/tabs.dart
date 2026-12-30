import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/marks.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';
import 'menu.dart';
import 'opening.dart';

/// A tab of a [SpectrumTabs].
///
/// {@category Navigation}
@immutable
class SpectrumTab {
  /// A tab with [label].
  const SpectrumTab({
    required this.label,
    this.semanticLabel,
    this.icon,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// The name for a screen reader, such as "Comments, 2 unread" for "Comments
  /// (2)"; the label when null.
  final String? semanticLabel;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// The height of the tabs of a [SpectrumTabs].
///
/// {@category Navigation}
enum SpectrumTabDensity {
  /// 48 high, for a page.
  regular(48, 32),

  /// 32 high, for a panel.
  compact(32, 24);

  const SpectrumTabDensity(this._height, this._gap);

  final double _height, _gap;
}

/// A row of tabs that show different content in the same place.
///
/// It has only the tabs: build the content for [selectedIndex] yourself.
/// Without space for all of them, it shows the selected one with a menu.
///
/// ```dart
/// SpectrumTabs(
///   tabs: const [SpectrumTab(label: 'Tasks'), SpectrumTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumTabs extends StatelessWidget {
  /// A row with [tabs].
  const SpectrumTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.density = SpectrumTabDensity.regular,
    this.direction = Axis.horizontal,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<SpectrumTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// The height of the tabs.
  final SpectrumTabDensity density;

  /// Whether the tabs are in a row or in a column.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the tabs, over [SpectrumThemeData.tabStyle]; `sideColor` is
  /// the line at the selected one.
  ///
  /// Set only this, `foregroundColor`, `textStyle`, `iconColor`, `iconSize` and
  /// `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    if (direction == Axis.vertical) return _all(context);
    return LayoutBuilder(
      builder: (context, room) =>
          _width(context) <= room.maxWidth + 0.5 || tabs.length < 2
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              widthFactor: room.hasBoundedWidth ? null : 1,
              child: _all(context),
            )
          : Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: _one(context),
            ),
    );
  }

  List<SpectrumStyle?> _layers(BuildContext context) => [
    style,
    SpectrumTheme.of(context).tabStyle,
  ];

  // How wide the row is with every name on one line.
  double _width(BuildContext context) {
    final part = SpectrumPart(context, _layers(context), const {});
    final painter = TextPainter(
      textDirection: part.direction,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var width = density._gap * (tabs.length - 1);
    for (final tab in tabs) {
      painter
        ..text = TextSpan(text: tab.label, style: _words(part))
        ..layout();
      width += painter.width.ceilToDouble();
      if (tab.icon != null) width += _sign(part) + part.gap;
    }
    painter.dispose();
    return width;
  }

  static double _sign(SpectrumPart part) => part.look.iconSize ?? part.px(20);

  static TextStyle _words(SpectrumPart part) =>
      part.text(part.words, part.colors.body);

  Widget _all(BuildContext context) {
    final layers = _layers(context);
    final change = onChanged;
    final part = SpectrumPart(context, layers, {
      WidgetState.selected,
      if (change == null || !tabs[selectedIndex].enabled) WidgetState.disabled,
    });
    final vertical = direction == Axis.vertical;
    final row = SpectrumGlideRow(
      index: selectedIndex,
      direction: direction,
      gap: vertical ? 0 : density._gap,
      piece: Align(
        alignment: vertical
            ? AlignmentDirectional.centerStart
            : Alignment.bottomCenter,
        child: _line(part, vertical: vertical),
      ),
      children: [
        for (final (i, tab) in tabs.indexed)
          _Tab(
            index: i,
            tab: tab,
            chosen: i == selectedIndex,
            enabled: change != null && tab.enabled,
            layers: layers,
            height: part.px(density._height),
            vertical: vertical,
          ),
      ],
    );
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      orientation: direction,
      semanticLabel: semanticLabel,
      child: row,
    );
  }

  static Widget _line(SpectrumPart part, {required bool vertical}) => SizedBox(
    width: vertical ? 2 : double.infinity,
    height: vertical ? double.infinity : 2,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: part.look.sideColor ?? part.inkOwn,
      ),
    ),
  );

  // One name, with a menu of the others.
  Widget _one(BuildContext context) {
    final layers = _layers(context);
    final change = onChanged;
    final chosen = tabs[selectedIndex];
    final columns = SpectrumMenuColumns(
      ticks: true,
      icons: tabs.any((tab) => tab.icon != null),
    );
    final theme = SpectrumTheme.of(context);
    return RawSelect<int>(
      options: [for (var i = 0; i < tabs.length; i++) i],
      value: selectedIndex,
      onChanged: change,
      semanticLabel: semanticLabel,
      mouseCursor: SystemMouseCursors.basic,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      displayStringForOption: (i) => tabs[i].semanticLabel ?? tabs[i].label,
      isOptionEnabled: (i) => tabs[i].enabled,
      presentation: RawSelectPopover<int>(
        motion: spectrumOpeningMotion,
        placement: const RawPopoverPlacement(
          gap: 8,
          margin: 12,
          matchAnchorWidth: false,
        ),
        surfaceBuilder: (context, info, menu) => SpectrumFloating(
          info: info,
          layers: [theme.menuStyle],
          clip: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 192,
              maxWidth: info.maxSize.width,
              maxHeight: info.maxSize.height,
            ),
            child: IntrinsicWidth(
              child: menu.buildList(context, padding: const EdgeInsets.all(8)),
            ),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: change == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = SpectrumPart(context, layers, {
            ...states.difference({if (field.isOpen) WidgetState.pressed}),
            if (field.isOpen) WidgetState.hovered,
          });
          final ink = part.ink(part.inkOwn);
          return SpectrumPressable(
            child: SpectrumSink(
              pressed: part.isPressed,
              child: SizedBox(
                height: part.px(density._height),
                child: Stack(
                  children: [
                    SpectrumSurfaceRing(
                      part: part,
                      child: Center(
                        widthFactor: 1,
                        child: SpectrumWords(
                          style: part.text(part.words, ink),
                          icon: part.iconInk(ink),
                          iconSize: _sign(part),
                          maxLines: 1,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: part.gap,
                            children: [
                              ?chosen.icon,
                              Flexible(child: Text(chosen.label)),
                              RotatedBox(
                                quarterTurns: 1,
                                child: SpectrumMark(
                                  SpectrumMarks.chevron100,
                                  width: part.px(10),
                                  color: part.iconInk(ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _line(part, vertical: false),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      optionBuilder: (context, i, states) => SpectrumMenuRow(
        label: Text(tabs[i].label, semanticsLabel: tabs[i].semanticLabel),
        leading: tabs[i].icon,
        chosen: i == selectedIndex,
        states: states,
        columns: columns,
        size: SpectrumSize.m,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('tabs', tabs.length))
      ..add(EnumProperty<SpectrumTabDensity>('density', density))
      ..add(EnumProperty<Axis>('direction', direction))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The focus ring for a text without a background.
class SpectrumSurfaceRing extends StatelessWidget {
  /// A ring around [child].
  const SpectrumSurfaceRing({
    super.key,
    required this.part,
    this.radius,
    required this.child,
  });

  /// The states and the style.
  final SpectrumPart part;

  /// The radius of the corners; a small one when null.
  final double? radius;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) => part.surface(
    SpectrumFace(
      fill: part.colors.base.withValues(alpha: 0),
      radius: radius ?? part.corners.box,
    ),
    sinks: false,
    child: child,
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.layers,
    required this.height,
    required this.vertical,
  });

  final int index;
  final SpectrumTab tab;
  final bool chosen, enabled, vertical;
  final List<SpectrumStyle?> layers;
  final double height;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: SpectrumPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = SpectrumPart(
        context,
        [spectrumInnerStyle(layers)],
        {...given, if (chosen) WidgetState.selected},
      );
      final c = part.colors;
      final ink = part.ink(
        chosen || part.isDisabled
            ? part.inkOwn
            : part.isActive
            ? c.body
            : c.subdued,
      );
      return SpectrumSurfaceRing(
        part: part,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: vertical ? 12 : 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: SpectrumWords(
                style: part.text(part.words, ink),
                icon: part.iconInk(ink),
                iconSize: SpectrumTabs._sign(part),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: part.gap,
                  children: [
                    ?tab.icon,
                    Flexible(
                      child: Text(tab.label, semanticsLabel: tab.semanticLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
