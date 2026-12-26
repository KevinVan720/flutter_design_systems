import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_layout.dart';
import 'row_place.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// In an [NothingListGroup] it fills its place on the card. By itself it shows
/// no face until it is pressed or under a pointer. The one that is [selected]
/// is filled, black on a light page and white on a dark one.
///
/// ```dart
/// NothingListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class NothingListTile extends StatelessWidget {
  /// A row that says [title].
  const NothingListTile({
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

  /// Its look over [NothingThemeData.listTileStyle]: the face, the
  /// words, the icons, the corner, the padding, the least size and the cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).listTileStyle];
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          context,
          NothingPart(context, layers, {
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
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) => NothingPressable(
        child: _row(context, NothingPart(context, layers, states)),
      ),
    );
  }

  Widget _row(BuildContext context, NothingPart part) {
    final c = part.colors;
    final type = part.type;
    final first = selected ? c.onMain : c.ink;
    final second = selected ? c.onMain.withValues(alpha: 0.7) : c.inkMuted;
    final quiet = part.isDisabled
        ? second.withValues(alpha: second.a * 0.38)
        : second;
    final least = part.look.minimumSize;
    final two = subtitle != null;
    return part.surface(
      nothingRowFace(part, selected: selected).copyWith(
        corners: NothingRowPlace.maybeOf(context)?.resolve(part.direction),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight:
              least?.height ?? (two ? part.tallRowHeight : part.rowHeight),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: 16,
              vertical: two && !part.isCompact ? 14 : 9,
            ),
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              color: part.iconInk(first),
              size: part.look.iconSize ?? part.iconSize,
            ),
            child: NothingRowLayout(
              lead: leading,
              words: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DefaultTextStyle(
                    style: part.text(type.body, part.ink(first)),
                    child: title,
                  ),
                  if (subtitle case final line?)
                    Padding(
                      padding: EdgeInsets.only(top: part.isCompact ? 1 : 2.5),
                      child: DefaultTextStyle(
                        style: type.secondary.copyWith(color: quiet),
                        child: line,
                      ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
