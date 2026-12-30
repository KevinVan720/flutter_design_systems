import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/choice_face.dart';
import '../../parts/content.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A small button that is on or off, such as a filter. Put several into a
/// `Wrap`.
///
/// [CivicChip.removable] is for a filter that is in use and is removed with a
/// press.
///
/// ```dart
/// CivicChip(
///   label: Text('Open now'),
///   selected: openNow,
///   onSelected: (on) => setState(() => openNow = on),
/// )
/// ```
class CivicChip extends StatelessWidget {
  /// A chip that is on or off.
  const CivicChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : onDeleted = null,
       deleteLabel = null;

  /// A chip that is removed with a press.
  const CivicChip.removable({
    super.key,
    required this.label,
    required this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : selected = false,
       onSelected = null;

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onSelected;

  /// Called when a removable chip is pressed.
  final VoidCallback? onDeleted;

  /// The name of a removable chip for a screen reader; when null, [label] and
  /// "Remove" in the app's language.
  final String? deleteLabel;

  /// An icon before the label.
  final Widget? icon;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.chipStyle].
  ///
  /// Also uses `depth` and `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final removable = onDeleted != null;
    final change = onSelected;
    final press = removable
        ? onDeleted
        : change == null
        ? null
        : () => change(!selected);
    final icon = this.icon;
    return RawTapTargetPadding(
      minSize: civicTapTarget(
        context,
        RawStyleOf([style, t.chipStyle], const {}),
      ),
      child: RawButton(
        onPressed: press,
        focusNode: focusNode,
        autofocus: autofocus,
        selected: !removable && selected,
        // A filter chip is a toggle button: a button that is selected.
        semanticSelected: removable ? null : selected,
        semanticLabel: removable
            ? (deleteLabel ?? civicTextOf(label))
            : civicTextOf(label),
        semanticHint: removable && deleteLabel == null
            ? RawWidgetsLocalizations.of(context).tagInputDeleteLabel
            : null,
        excludeSemantics: true,
        mouseCursor: press == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        builder: (context, states, _) => CivicChoiceSurface(
          states: states,
          styles: [style, t.chipStyle],
          edge: false,
          minHeight: t.density.height(40),
          padding: EdgeInsets.symmetric(
            horizontal: CivicSpacing.s12 + t.density.paddingDelta,
            vertical: CivicSpacing.s4,
          ).clamp(EdgeInsets.zero, EdgeInsetsGeometry.infinity),
          textStyle: text.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          // Its glyphs grow with the reader's text, as its words do.
          leading: switch (icon) {
            final glyph? => IconTheme.merge(
              data: const IconThemeData(applyTextScaling: true),
              child: glyph,
            ),
            null => null,
          },
          child: removable
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CivicSpacing.s8,
                  children: [
                    Flexible(child: label),
                    const CivicGlyph(
                      RawGlyph.close,
                      size: 18,
                      applyTextScaling: true,
                    ),
                  ],
                )
              : label,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
