import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/button_face.dart';
import '../../parts/menu_row.dart';
import '../../parts/spring.dart';
import '../../theme.dart';
import '../tooltip/tooltip.dart';
import '../../parts/glyph_slot.dart';

/// An entry in the menu of a [CivicSplitButton].
///
/// ```dart
/// CivicSplitAction('Save and come back later', onPressed: () {})
/// ```
@immutable
class CivicSplitAction {
  /// An entry with [label].
  const CivicSplitAction(
    this.label, {
    required this.onPressed,
    this.labelWidget,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Called when it is picked, after the menu has closed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. Its text is then red.
  final bool isDestructiveAction;
}

/// A button with a second, narrow one beside it that opens a menu with related
/// [actions].
///
/// The unnamed constructor is the main action of a page,
/// [CivicSplitButton.secondary] another one. Don't put an action only in the
/// menu.
///
/// ```dart
/// CivicSplitButton(
///   label: Text('Send application'),
///   onPressed: () {},
///   actions: [
///     CivicSplitAction('Save and come back later', onPressed: () {}),
///     CivicSplitAction('Print your answers', onPressed: () {}),
///   ],
/// )
/// ```
class CivicSplitButton extends StatelessWidget {
  /// The main action of a page.
  const CivicSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.expand,
    this.style,
    this.controller,
  }) : _secondary = false;

  /// Another action.
  const CivicSplitButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.expand,
    this.style,
    this.controller,
  }) : _secondary = true;

  final bool _secondary;

  /// The label.
  final Widget label;

  /// Called when the main action is pressed; null disables both halves.
  final VoidCallback? onPressed;

  /// The entries of the menu, in order.
  final List<CivicSplitAction> actions;

  /// The name of the second half, for a screen reader and its tooltip; "More
  /// options" in the app's language when null.
  final String? menuLabel;

  /// Whether it fills the available width; when null, only in a window below
  /// 600 wide.
  final bool? expand;

  /// The style of both halves, over the theme's for the kind of button.
  ///
  /// Doesn't use `shadows`. Also uses `iconColor`, `alignment` and `depth`.
  final CivicStyle? style;

  /// Opens and closes the menu; null creates one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) {
    final kind = _secondary
        ? CivicButtonKind.secondary
        : CivicButtonKind.primary;
    final words =
        menuLabel ?? RawWidgetsLocalizations.of(context).splitButtonMenuLabel;
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    final stretch = expand ?? width < CivicLayout.medium;
    final glyphs = actions.any((a) => a.icon != null);
    final split = RawSplitButton(
      label: civicTextOf(label) ?? '',
      onPressed: onPressed,
      menuLabel: words,
      controller: controller,
      highlightFollowsPointer: false,
      minimumSize: Size.square(context.civicTheme.controlHeight),
      // Under the pair from the action's start: a menu wider than the pair
      // grows toward the column's room, not past its start.
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        gap: CivicSpacing.s8,
        preferredExtent: 240,
      ),
      // Disabled, both halves are: a menu of an action that can't be taken
      // stays shut.
      actions: [
        if (onPressed != null)
          for (final a in actions)
            RawSplitAction(label: a.label, onPressed: a.onPressed, data: a),
      ],
      // The two halves share one height, however the action's words wrap.
      layoutBuilder: (context, main, toggle) => IntrinsicHeight(
        child: Row(
          mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // A seam of the page between the two faces: two buttons, joined.
          spacing: CivicSpacing.s2,
          children: [
            if (stretch) Expanded(child: main) else Flexible(child: main),
            CivicTooltip(
              message: words,
              excludeFromSemantics: true,
              child: toggle,
            ),
          ],
        ),
      ),
      // The pressable centres a face at its own size: each is told to take
      // its slot's height, and spanning, the action its width.
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, :isOpen) = details;
        return SizedBox(
          width: stretch && part == RawSplitPart.main ? double.infinity : null,
          height: double.infinity,
          child: switch (part) {
            RawSplitPart.main => CivicButtonSurface(
              states: states,
              kind: kind,
              style: style,
              outerEnd: false,
              child: label,
            ),
            RawSplitPart.toggle => CivicButtonSurface(
              states: states,
              kind: kind,
              style: style,
              outerStart: false,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: CivicSpacing.s12,
              ),
              child: CivicSpringValue(
                value: isOpen ? 1 : 0,
                role: CivicMotionRole.state,
                builder: (context, turn, _) => Transform.rotate(
                  angle: turn * math.pi,
                  child: const CivicGlyph(RawGlyph.dropdown, size: 24),
                ),
              ),
            ),
          },
        );
      },
      itemBuilder: (context, action, states) {
        final a = action.data! as CivicSplitAction;
        return CivicMenuRow(
          label: a.label,
          labelWidget: a.labelWidget,
          states: states,
          icon: a.icon,
          glyphColumn: glyphs,
          destructive: a.isDestructiveAction,
        );
      },
      surfaceBuilder: (context, info, items) => civicRise(
        animation: info.animation,
        fromAbove: info.side == RawPopoverSide.below,
        child: CivicMenuPanel(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: info.maxSize.height),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
    // Beside its column's start, its menu measured from the two faces, not
    // from the column.
    return stretch
        ? split
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: split,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<CivicSplitAction>('actions', actions))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(FlagProperty('secondary', value: _secondary, ifTrue: 'secondary'))
      ..add(DiagnosticsProperty<bool>('expand', expand, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
