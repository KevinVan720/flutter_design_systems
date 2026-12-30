import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'corners.dart';
import 'face.dart';
import 'styled.dart';

/// The frame of a text field: the label, the line below the text, and the help
/// or error text.
class LedgerFieldFrame extends StatelessWidget {
  /// A frame around [line].
  const LedgerFieldFrame({
    required this.parts,
    required this.line,
    this.focusNode,
    this.displayLabel,
    this.labelCursor = SystemMouseCursors.click,
    this.ruled = true,
    this.style,
    super.key,
  });

  /// Whether there is one line below the whole field. If false, [line] draws
  /// its own, and the style's background, border and sizes.
  final bool ruled;

  /// The label and the texts, from ui_core's [RawInputDecorator].
  final RawInputDecoratorDetails parts;

  /// The label that is shown, when the field has another name for a screen
  /// reader.
  final String? displayLabel;

  /// The field itself.
  final Widget line;

  /// What takes the focus when the label is pressed.
  final FocusNode? focusNode;

  /// The mouse cursor over the label.
  final MouseCursor labelCursor;

  /// The style of the field, over [LedgerComponentThemes.textField].
  final RawStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('ruled', value: ruled, ifTrue: 'ruled'))
      ..add(DiagnosticsProperty<RawInputDecoratorDetails>('parts', parts))
      ..add(StringProperty('displayLabel', displayLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<MouseCursor>('labelCursor', labelCursor))
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // Wrong: an error, or marked invalid with no words to say why.
    final wrong = parts.isError;
    final so = RawStyleOf(
      [style, t.components.textField],
      {
        if (!parts.enabled) WidgetState.disabled,
        if (wrong) WidgetState.error,
        if (parts.focused) WidgetState.focused,
      },
    );
    final rule = so.edgeOver(
      !parts.enabled
          ? t.border
          : wrong
          ? t.danger
          : t.headRule,
    );
    // A line that rules its own parts draws the style on them.
    final own = !this.ruled;
    final room = own ? null : so.padding(Directionality.of(context));
    final paper = own ? null : so.backgroundColor;
    // A ring in the style's side takes the rule's place. A plain one keeps
    // its width in an error's or a disabled field's own colour; a side given
    // for those states is drawn as given.
    final ring = own
        ? null
        : so.sideOver(
            !parts.enabled
                ? t.border
                : wrong
                ? t.danger
                : t.headRule,
          );
    final lift = own ? null : so.lift(null);
    final sized = own
        ? const BoxConstraints()
        : so.sized(const BoxConstraints());
    Widget line = this.line;
    if (room != null) line = Padding(padding: room, child: line);
    if (sized != const BoxConstraints()) {
      line = ConstrainedBox(constraints: sized, child: line);
    }
    if (ring != null || lift != null || (!own && ledgerGivesCorners(so))) {
      line = DecoratedBox(
        decoration: RawBoxDecoration(
          color: paper,
          borderRadius: ledgerRadius(t, so, RawCorner.none),
          border: ring == null ? null : Border.fromBorderSide(ring),
          boxShadow: lift,
        ),
        child: line,
      );
    } else if (paper != null) {
      line = ColoredBox(color: paper, child: line);
    }
    final ruled = this.ruled && ring == null;
    final label = displayLabel ?? parts.labelText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: _labelGap),
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: parts.enabled ? focusNode?.requestFocus : null,
                child: MouseRegion(
                  cursor: parts.enabled && focusNode != null
                      ? labelCursor
                      : MouseCursor.defer,
                  child: Text.rich(
                    TextSpan(
                      text: upperCaseFor(
                        label,
                        Localizations.maybeLocaleOf(context),
                      ),
                      children: [
                        if (parts.required)
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: wrong ? t.over : t.accent),
                          ),
                      ],
                    ),
                    style: t.label.colored(
                      parts.enabled ? t.textSecondary : t.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (!ruled)
          LedgerFieldRuled(node: focusNode, child: line)
        else
          LedgerSurface(
            style: LedgerSurfaceStyle(foregroundColor: rule),
            duration: LedgerTheme.of(context).motion.baseDuration,
            builder: (context, s, line) => Stack(
              children: [
                line!,
                // The rules are paint over the line's foot: a tap there
                // reaches the line (a ColoredBox would take it).
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  height: 1,
                  child: IgnorePointer(
                    child: ColoredBox(color: s.foregroundColor),
                  ),
                ),
                // Focus doubles the rule: a second line over the first, the
                // focus rule's gap apart, as a ledger rules a total.
                LedgerEase(
                  value: parts.focused && parts.enabled ? 1 : 0,
                  duration: LedgerTheme.of(context).motion.baseDuration,
                  builder: (context, drawn, _) => PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 1 + LedgerChromeMetrics.focusGap,
                    height: 1,
                    child: IgnorePointer(
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: drawn.clamp(0.0, 1.0),
                        child: ColoredBox(color: s.foregroundColor),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            child: LedgerFieldRuled(node: focusNode, child: line),
          ),
        if (parts.error case final error?)
          _ground(
            Padding(
              padding: const EdgeInsets.only(top: _noteGap),
              child: DefaultTextStyle(
                style: t.bodySmall.sized(12).line(16).colored(t.over),
                child: error,
              ),
            ),
          )
        else if (parts.helper case final help?)
          _ground(
            Padding(
              padding: const EdgeInsets.only(top: _noteGap),
              child: DefaultTextStyle(
                style: t.bodySmall.sized(12).line(16).colored(t.textTertiary),
                child: help,
              ),
            ),
          ),
      ],
    );
  }

  // The field's ground under its help or error: a press there focuses the
  // field, as a press on its label does, so a tap reaches all of the box a
  // screen reader outlines. It adds nothing a screen reader hears.
  Widget _ground(Widget note) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: parts.enabled ? focusNode?.requestFocus : null,
    child: note,
  );

  static const double _labelGap = 2;
  static const double _noteGap = 6;
}

/// Tells a [LedgerPressable] in a field that the field shows the focus of
/// [node] itself.
class LedgerFieldRuled extends InheritedWidget {
  /// Tells [child] that the field shows the focus of [node].
  const LedgerFieldRuled({required this.node, required super.child, super.key});

  /// The focus node of the field.
  final FocusNode? node;

  /// Whether a field around [context] shows the focus of [node].
  static bool rules(BuildContext context, FocusNode? node) =>
      node != null &&
      context.dependOnInheritedWidgetOfExactType<LedgerFieldRuled>()?.node ==
          node;

  @override
  bool updateShouldNotify(LedgerFieldRuled oldWidget) => oldWidget.node != node;
}
