import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small choice or a filter: a pill with a thin edge, filled while it is on.
///
/// ```dart
/// NothingChip(
///   label: const Text('Billable'),
///   selected: billable,
///   onSelected: (on) => setState(() => billable = on),
/// )
/// ```
///
/// {@category Inputs}
class NothingChip extends StatelessWidget {
  /// A chip that says [label].
  const NothingChip({
    super.key,
    required this.label,
    this.count,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// How many it finds, small after its words.
  final String? count;

  /// Whether it is on.
  final bool selected;

  /// Called with the value a press asks for; null for a chip that only says
  /// something.
  final ValueChanged<bool>? onSelected;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [NothingThemeData.chipStyle]: the face, its edge, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.chipStyle];
    final change = onSelected;
    return RawButton(
      onPressed: change == null || !enabled ? null : () => change(!selected),
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: NothingPart.cursor(
        layers,
        enabled: enabled && change != null,
      ),
      builder: (context, given, _) {
        // A chip that only says something is not off.
        final states = {
          for (final state in given)
            if (state != WidgetState.disabled || !enabled) state,
          if (!enabled) WidgetState.disabled,
        };
        final part = NothingPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(selected ? c.onMain : c.ink, solid: selected);
        final least = part.look.minimumSize;
        final glyph = icon;
        return NothingPressable(
          child: part.surface(
            NothingFace(
              fill: selected ? part.overSolid(c.main) : part.veil,
              line: selected ? null : c.rim,
              radius: part.corners.control,
            ),
            shrink: 0.9,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 0,
                minHeight: least?.height ?? part.chipHeight,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsetsDirectional.fromSTEB(
                    glyph == null ? 14 : 11,
                    6,
                    14,
                    6,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: nothingWords(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (glyph != null) ...[glyph, const SizedBox(width: 6)],
                        Flexible(child: label),
                        if (count case final number?)
                          Transform.translate(
                            offset: const Offset(0, -3),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 3,
                              ),
                              child: Opacity(
                                opacity: 0.75,
                                child: Text(
                                  number,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    style: part.text(part.type.label, ink),
                    icon: part.iconInk(ink, solid: true),
                    iconSize: part.look.iconSize ?? 18,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
