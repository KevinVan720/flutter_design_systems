import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_layout.dart';

/// Rows under one another in a box with a thin edge and a line between them.
///
/// A [quiet] one has no box. It is as high as its rows; put it in a scroll view
/// where they may be many.
///
/// ```dart
/// SpectrumList(
///   children: [
///     for (final task in tasks)
///       SpectrumListTile(
///         title: Text(task.name),
///         onPressed: () => open(task),
///       ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class SpectrumList extends StatelessWidget {
  /// The rows [children].
  const SpectrumList({
    super.key,
    required this.children,
    this.quiet = false,
    this.semanticLabel,
    this.style,
  });

  /// The rows, usually [SpectrumListTile]s.
  final List<Widget> children;

  /// Whether it has no box.
  final bool quiet;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.listStyle]: the box, its edge and the
  /// corner.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).listStyle,
    ], const {});
    final c = part.colors;
    final edge = quiet ? 0.0 : 1.0;
    final own =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control);
    Radius inner(Radius r) => Radius.elliptical(
      (r.x - edge).clamp(0, double.infinity),
      (r.y - edge).clamp(0, double.infinity),
    );
    final last = children.length - 1;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          SpectrumRowPlace(
            isLast: i == last,
            corners: quiet
                ? own
                : BorderRadius.vertical(
                    top: i == 0 ? inner(own.topLeft) : Radius.zero,
                    bottom: i == last ? inner(own.bottomLeft) : Radius.zero,
                  ),
            child: child,
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: quiet
          ? rows
          : SpectrumSurface(
              face: part.rimmed(
                SpectrumFace(
                  fill: part.look.backgroundColor ?? c.gray[25],
                  line: part.look.sideColor ?? c.gray[300],
                  corners: own,
                ),
              ),
              child: Padding(padding: EdgeInsets.all(edge), child: rows),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Where a row stands in its list. Not exported.
class SpectrumRowPlace extends InheritedWidget {
  /// [child] with [corners].
  const SpectrumRowPlace({
    super.key,
    required this.isLast,
    required this.corners,
    required super.child,
  });

  /// Whether no row is under it.
  final bool isLast;

  /// The corners it shares with its list.
  final BorderRadius corners;

  /// The place of the row at [context].
  static SpectrumRowPlace? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumRowPlace>();

  @override
  bool updateShouldNotify(SpectrumRowPlace old) =>
      old.isLast != isLast || old.corners != corners;
}

/// A row of a [SpectrumList]: words, a line about them, something before them
/// and something at its end.
///
/// With an [onSelectedChanged] it has a check box; a press anywhere on the row
/// checks it, unless the row has an [onPressed] of its own.
///
/// ```dart
/// SpectrumListTile(
///   title: const Text('Proof the studio map'),
///   description: const Text('Open studio'),
///   leading: const SpectrumIcon(SpectrumIcons.file),
///   onPressed: openTask,
/// )
/// ```
///
/// {@category Containers}
class SpectrumListTile extends StatelessWidget {
  /// A row that says [title].
  const SpectrumListTile({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.isSelected = false,
    this.onSelectedChanged,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// Its first line.
  final Widget title;

  /// Its second line.
  final Widget? description;

  /// What stands before the words: an icon, a picture.
  final Widget? leading;

  /// What stands at its end: words, or a quiet tool.
  final Widget? trailing;

  /// Called on a press; null for a row that is not pressed.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is chosen.
  final bool isSelected;

  /// Called with whether it is chosen; null for a row without a check box.
  final ValueChanged<bool>? onSelectedChanged;

  /// Whether it can be used.
  final bool enabled;

  /// What a screen reader says in place of its words.
  final String? semanticLabel;

  /// Its focus where it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states where it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.listTileStyle]: the face, the words, the
  /// icons, the padding and the least size.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).listTileStyle];
    final choose = onSelectedChanged;
    final chooses = choose != null && onPressed == null;
    final press = onPressed ?? (chooses ? () => choose(!isSelected) : null);
    if (press == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          context,
          SpectrumPart(context, layers, {
            if (isSelected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    final apart = trailing != null || choose != null && !chooses;
    return RawButton(
      onPressed: enabled ? press ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      role: chooses ? RawButtonRole.checkbox : RawButtonRole.button,
      checked: chooses ? isSelected : null,
      selected: isSelected,
      semanticSelected: !chooses && isSelected ? true : null,
      semanticLabel: semanticLabel,
      // What can be pressed on it is reached apart from it.
      mergeSemantics: !apart,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) {
        final row = _row(context, SpectrumPart(context, layers, states));
        return apart ? row : SpectrumPressable(child: row);
      },
    );
  }

  Widget _row(BuildContext context, SpectrumPart part) {
    final c = part.colors;
    final place = SpectrumRowPlace.maybeOf(context);
    final Color fill;
    if (isSelected) {
      fill = Color.lerp(c.gray[25], c.gray[900], part.isActive ? 0.1 : 0.07)!;
    } else {
      fill = c.gray[900].withValues(alpha: part.isActive ? 0.05 : 0);
    }
    final ink = part.ink(
      isSelected || part.isDisabled
          ? part.inkOwn
          : part.isActive
          ? c.body
          : c.subdued,
    );
    final choose = onSelectedChanged;
    final end = trailing;
    final more = description;
    final lined = place != null && !place.isLast;
    final row = Padding(
      padding: part.padding(
        EdgeInsetsDirectional.fromSTEB(
          part.px(12),
          8,
          end == null || end is Text || end is SpectrumIcon ? part.px(12) : 6,
          8,
        ),
      ),
      child: SpectrumWords(
        style: part.text(part.words, ink),
        icon: part.iconInk(ink),
        iconSize: part.look.iconSize ?? part.line,
        child: SpectrumRowLayout(
          lead: choose == null && leading == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (choose != null) ...[
                      if (onPressed == null)
                        spectrumCheckFace(
                          SpectrumPart(context, const [], {
                            ...part.states.difference(const {
                              WidgetState.focused,
                              WidgetState.pressed,
                            }),
                          }),
                          value: isSelected,
                          emphasized: false,
                        )
                      else
                        SpectrumCheckbox(
                          value: isSelected,
                          onChanged: enabled
                              ? (value) => choose(value ?? false)
                              : null,
                        ),
                      if (leading != null) const SizedBox(width: 8),
                    ],
                    ?leading,
                  ],
                ),
          words: more == null
              ? title
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    title,
                    DefaultTextStyle(
                      style: part.type.ui.s.copyWith(
                        color: part.isDisabled ? c.disabled : c.subdued,
                      ),
                      child: more,
                    ),
                  ],
                ),
          end: end,
          gap: 8,
        ),
      ),
    );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: lined
            ? Border(
                bottom: BorderSide(
                  color: isSelected
                      ? c.gray[300].withValues(alpha: 0)
                      : c.gray[300],
                ),
              )
            : null,
      ),
      child: SpectrumSurface(
        fades: false,
        face: part.rimmed(
          SpectrumFace(
            fill: part.look.backgroundColor ?? fill,
            corners:
                part.look.borderRadius?.resolve(part.direction) ??
                place?.corners ??
                BorderRadius.circular(part.corners.control),
            focus: part.isFocused && !part.isDisabled,
            focusGap: -2,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                part.look.minimumSize?.height ??
                (part.scale == SpectrumScale.medium ? 40 : 63) -
                    (lined ? 0 : 1),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: lined ? 1 : 0),
            child: row,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'chosen'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
