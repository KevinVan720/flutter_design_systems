import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The page's main action on a phone: an accent disc over the end of the page's
/// foot.
///
/// In a wide window the action is a `SpectrumButton` in the page's bar.
///
/// ```dart
/// SpectrumFloatingActionButton(
///   icon: const SpectrumIcon(SpectrumIcons.add),
///   semanticLabel: 'New project',
///   onPressed: create,
/// )
/// ```
///
/// {@category Actions}
class SpectrumFloatingActionButton extends StatelessWidget {
  /// A button with [icon].
  const SpectrumFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(
         semanticLabel != null || label != null,
         'A button with an icon alone needs a semanticLabel.',
       );

  /// Its icon.
  final Widget icon;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Words after the icon.
  final Widget? label;

  /// What a screen reader says, where no [label] shows.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.floatingActionButtonStyle]: the disc, the
  /// icon, the words and the padding.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: SpectrumPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = SpectrumPart(context, layers, states);
          final c = part.colors;
          final (rest, active) = c.strongFill(c.accent);
          final size = part.px(44);
          final ink = part.ink(
            part.isDisabled ? c.disabled : const Color(0xFFFFFFFF),
          );
          final words = label;
          return SpectrumPressable(
            child: part.surface(
              SpectrumFace(
                fill: part.isDisabled
                    ? c.disabledFill
                    : part.isActive
                    ? active
                    : rest,
                radius: double.infinity,
                elevation: part.isDisabled
                    ? SpectrumElevation.none
                    : SpectrumElevation.elevated,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: size, minHeight: size),
                child: Padding(
                  padding: words == null
                      ? EdgeInsets.all(part.px(12))
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(18, 10, 24, 10),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: SpectrumWords(
                      style: part.text(spectrumWeight(part.words, 700), ink),
                      icon: part.iconInk(ink),
                      iconSize: part.look.iconSize ?? part.px(20),
                      child: words == null
                          ? icon
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: [
                                icon,
                                Flexible(child: words),
                              ],
                            ),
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
