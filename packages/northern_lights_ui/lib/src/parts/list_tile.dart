import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_layout.dart';

/// A row of a list, with a title, a second line, and something at its start and
/// its end.
///
/// ```dart
/// AuroraListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class AuroraListTile extends StatelessWidget {
  /// A row with [title].
  const AuroraListTile({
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

  /// The title.
  final Widget title;

  /// The second line.
  final Widget? subtitle;

  /// What is before the title, such as an icon or a picture.
  final Widget? leading;

  /// What is at the end, such as a switch or a value.
  final Widget? trailing;

  /// Called when pressed; null: it can't be pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is the chosen one.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null reads the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [AuroraThemeData.listTileStyle]: the light, the
  /// background, the text, the icons, the corners, the space inside, the
  /// smallest size and the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).listTileStyle];
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          AuroraPart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      // A control at the row's end, such as its menu, is reached apart from it.
      mergeSemantics: trailing == null,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AuroraPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) {
        final row = _row(AuroraPart(context, layers, states));
        // A row is as tall as a finger needs; what makes a target larger would
        // make one node of the row and its control.
        return trailing == null
            ? AuroraPressable(child: row)
            : AuroraTouch(child: row);
      },
    );
  }

  Widget _row(AuroraPart part) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    final AuroraFace face;
    if (selected) {
      face = AuroraFace(
        fill: part.isPlain
            ? (part.isOver ? c.chosenOver : c.chosen)
            : (part.isOver ? part.raisedOver : c.raised),
        radius: 13,
        flare: part.isPlain
            ? null
            : const AuroraFlare(strength: 0.62, width: 0.34, height: 15),
      );
    } else {
      final here = part.isOver || (part.isFocused && !part.isDisabled);
      face = AuroraFace(
        fill: part.isPlain && part.isPressed ? part.raisedOver : c.piece,
        hairline: 0.05,
        radius: 13,
        opacity: here ? 1 : 0,
      );
    }
    return part.surface(
      face,
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? 52,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.inkMuted), size: 18),
            child: AuroraRowLayout(
              lead: leading,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
