import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The page's main action on a disc over the page's corner.
///
/// Notes at the foot of the page stay clear of it.
///
/// ```dart
/// NothingFloatingActionButton(
///   icon: const NothingIcon(NothingIcons.add),
///   semanticLabel: 'New task',
///   onPressed: addTask,
/// )
/// ```
///
/// {@category Actions}
class NothingFloatingActionButton extends StatelessWidget {
  /// A round button with [icon], or a longer one with a [label] too.
  const NothingFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.accent = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(
         semanticLabel != null || label != null,
         'A button with an icon alone needs a semanticLabel.',
       );

  /// The icon.
  final Widget icon;

  /// Words beside it.
  final Widget? label;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// Whether it has the theme's accent: the one thing that matters.
  final bool accent;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [NothingThemeData.floatingActionButtonStyle]: the
  /// face, the words, the icon and its size, the corner, the padding and the
  /// cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: NothingPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = NothingPart(context, layers, states);
          final c = part.colors;
          final size = part.isCompact ? 56.0 : 63.0;
          final ink = part.ink(accent ? c.onAccent : c.onMain, solid: true);
          return NothingPressable(
            child: part.surface(
              NothingFace(
                fill: accent
                    ? part.isOver
                          ? Color.lerp(c.accent, const Color(0xFFFFFFFF), 0.22)!
                          : c.accent
                    : part.overSolid(c.main),
                radius: part.corners.control,
              ),
              shrink: 0.9,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: size, minHeight: size),
                child: Padding(
                  padding: label == null
                      ? EdgeInsets.zero
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(20, 12, 26, 12),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: nothingWords(
                      label == null
                          ? icon
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                icon,
                                const SizedBox(width: 10),
                                Flexible(child: label!),
                              ],
                            ),
                      style: part.text(part.type.label, ink),
                      icon: part.iconInk(ink, solid: true),
                      iconSize: part.look.iconSize ?? 24,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
