import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_layout.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// It shows no face until it is pressed or under a pointer; [selected] it lies
/// on a piece lit from below.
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
  /// A row that says [title].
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

  /// Its look over [AuroraThemeData.listTileStyle]: the light, the face, the
  /// words, the icons, the corner, the padding, the least size and the cursor.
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
