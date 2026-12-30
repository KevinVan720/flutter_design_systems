import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/menu_row.dart';
import '../../parts/style_slots.dart';
import '../../parts/tip_hold.dart';
import '../../theme.dart';
import '../section-break/section_break.dart' show civicDividerColor;

/// A row of a [CivicMenu].
///
/// ```dart
/// CivicMenuItem(value: 'print', label: 'Print this page', icon: Icon(LucideIcons.printer))
/// ```
@immutable
class CivicMenuItem<T> {
  /// A row with [label] that gives [value].
  const CivicMenuItem({
    required this.value,
    required this.label,
    this.labelWidget,
    this.icon,
    this.checked,
    this.trailing,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.startsGroup = false,
  });

  /// The value for [CivicMenu.onSelected].
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it is selected, shown by a check mark; null for a row that can't be selected, such as a command.
  final bool? checked;

  /// A second text at the end, such as a keyboard shortcut.
  final String? trailing;

  /// Whether the action is destructive, such as deleting. Its text is then red.
  final bool isDestructiveAction;

  /// Whether it can be pressed.
  final bool enabled;

  /// Whether a line above it starts a new group.
  final bool startsGroup;
}

/// A menu that opens from a button.
///
/// [builder] builds the button and opens the menu with `anchor.toggle`. Don't put the main action of a page into a
/// menu.
///
/// ```dart
/// CivicMenu<String>(
///   semanticLabel: 'Application actions',
///   items: const [
///     CivicMenuItem(value: 'print', label: 'Print this page'),
///     CivicMenuItem(value: 'withdraw', label: 'Withdraw application', isDestructiveAction: true, startsGroup: true),
///   ],
///   onSelected: (action) {},
///   builder: (context, anchor) => CivicButton.secondary(
///     onPressed: anchor.toggle,
///     child: const Text('Actions'),
///   ),
/// )
/// ```
class CivicMenu<T> extends StatelessWidget {
  /// A menu with [items].
  const CivicMenu({
    super.key,
    required this.items,
    required this.onSelected,
    required this.builder,
    this.semanticLabel,
    this.controller,
    this.onOpenChanged,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The rows, in order.
  final List<CivicMenuItem<T>> items;

  /// Called with the value of the pressed row, after the menu has closed.
  final ValueChanged<T> onSelected;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name of the menu for a screen reader.
  final String? semanticLabel;

  /// Opens and closes the menu; null creates one.
  final MenuController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Which side of the button it is aligned with; the start unless you set it.
  final RawPopoverAlign align;

  /// Its style, over [CivicThemeData.menuStyle].
  ///
  /// Doesn't use `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: civicSpringOf(context.civicTheme.motion.state).dampingRatio,
      stiffness: civicSpringOf(context.civicTheme.motion.state).stiffness,
    ),
    controller: controller,
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    onOpenChanged: onOpenChanged,
    placement: RawPopoverPlacement(
      gap: CivicSpacing.s8,
      align: align,
      preferredExtent: 240,
      matchAnchorWidth: false,
    ),
    // While the menu is open the control's tip stands down: it would stand
    // over the menu's rows.
    anchorBuilder: (context, anchor) =>
        CivicTipHold(held: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) => civicRise(
      animation: info.animation,
      fromAbove: info.side == RawPopoverSide.below,
      child: CivicMenuPanel(
        style: style,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: info.maxSize.height),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (item.startsGroup && i > 0) const CivicMenuDivider(),
                  RawMenuRow(
                    onPressed: item.enabled
                        ? () {
                            info.close();
                            onSelected(item.value);
                          }
                        : null,
                    checked: item.checked,
                    semanticLabel: item.label,
                    mouseCursor: item.enabled
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    builder: (context, states) => CivicMenuRow(
                      label: item.label,
                      labelWidget: item.labelWidget,
                      states: states,
                      icon: item.icon,
                      glyphColumn: items.any((i) => i.icon != null),
                      trailing: item.trailing,
                      checked: item.checked ?? false,
                      destructive: item.isDestructiveAction,
                      style: style,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CivicMenuItem<T>>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line between two groups of a menu.
class CivicMenuDivider extends StatelessWidget {
  /// A line.
  const CivicMenuDivider({super.key, this.style});

  /// Its style, over [CivicThemeData.dividerStyle].
  ///
  /// Uses only `edge`, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final so = RawStyleOf([style, context.civicTheme.dividerStyle], const {});
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(vertical: CivicSpacing.s4),
      child: SizedBox(
        height: civicAsksSize(so)
            ? civicAskedSize(so, const Size(0, 1)).height
            : 1,
        child: ColoredBox(color: civicDividerColor(context, style)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
    );
  }
}
