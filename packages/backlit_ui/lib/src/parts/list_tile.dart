import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'row_layout.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// It lies on the wall until it is pressed or under a pointer, when a panel
/// comes under it; [selected] it is on a panel with a lamp behind it.
///
/// ```dart
/// BacklitListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class BacklitListTile extends StatelessWidget {
  /// A row that says [title].
  const BacklitListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// Its first line.
  final Widget title;

  /// Its second line.
  final Widget? subtitle;

  /// What stands before the words.
  final Widget? leading;

  /// What stands after them.
  final Widget? trailing;

  /// Called on a press; null for a row that is not pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is the one chosen.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// What a screen reader says in place of its words.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.listTileStyle]: the light, the panel, the
  /// words, the icons, the corner, the padding, the least size and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).listTileStyle];
    // Rows of large text stand further apart.
    final above = MediaQuery.textScalerOf(context).scale(7);
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          BacklitPart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
          above,
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      // A button at the row's end is heard as one of its own.
      mergeSemantics: trailing == null,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: BacklitPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) => BacklitPressable(
        child: _row(BacklitPart(context, layers, states), above),
      ),
    );
  }

  Widget _row(BacklitPart part, double above) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    final here = part.isOver || (part.isFocused && !part.isDisabled);
    return part.surface(
      isWall: true,
      BacklitFace(
        fill: selected || part.isPlain ? part.raised : c.panel,
        radius: 18,
        gap: 8,
        opacity: selected || here ? 1 : 0,
        lamp: selected && !part.isPlain ? backlitChosenLamp : null,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? 56,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(horizontal: 14, vertical: above),
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.inkMuted), size: 20),
            child: BacklitRowLayout(
              lead: switch (leading) {
                final lead? when selected => BacklitOnRaised(child: lead),
                final lead => lead,
              },
              words: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DefaultTextStyle(
                    style: part.text(type.bodyStrong, part.ink(c.ink)),
                    child: title,
                  ),
                  if (subtitle case final second?)
                    DefaultTextStyle(
                      style: type.secondary.copyWith(color: quiet),
                      child: second,
                    ),
                ],
              ),
              end: trailing == null
                  ? null
                  : DefaultTextStyle(
                      style: type.secondary.copyWith(
                        color: quiet,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      child: trailing!,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
