import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'button.dart' show OneButton;
import 'common.dart';
import 'popover.dart' show OneFloating;
import 'well.dart' show OneFieldButton;

/// A label, a help text and an error text for a control of your own. [OneTextField] and [OneSelect] have theirs.
///
/// {@category Inputs}
class OneField extends StatelessWidget {
  /// A field around [child].
  const OneField({
    super.key,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    required this.child,
  });

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText]. An empty text only marks the control as an error.
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control. A press on the label focuses it.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label, the control and the help text as one; null lets the control decide.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => oneField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    gap: 6,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'));
  }
}

/// Tells whether the text of a field has the focus, or only something beside it, such as a button in the field.
class OneTypedFocus extends StatefulWidget {
  /// Calls [builder] with whether the text has the focus.
  const OneTypedFocus({
    super.key,
    required this.hasFocus,
    required this.builder,
  });

  /// Whether something in the field has the focus.
  final bool hasFocus;

  /// Builds the field.
  final Widget Function(BuildContext context, bool isTyped) builder;

  @override
  State<OneTypedFocus> createState() => _OneTypedFocusState();
}

class _OneTypedFocusState extends State<OneTypedFocus> {
  bool _typed = false;

  @override
  void initState() {
    super.initState();
    if (widget.hasFocus) FocusManager.instance.addListener(_look);
    _typed = widget.hasFocus;
  }

  @override
  void didUpdateWidget(OneTypedFocus old) {
    super.didUpdateWidget(old);
    if (widget.hasFocus == old.hasFocus) return;
    if (widget.hasFocus) {
      FocusManager.instance.addListener(_look);
      _typed = _isTyped();
    } else {
      FocusManager.instance.removeListener(_look);
      _typed = false;
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_look);
    super.dispose();
  }

  void _look() {
    final typed = widget.hasFocus && _isTyped();
    if (typed != _typed) setState(() => _typed = typed);
  }

  bool _isTyped() {
    var typed = false;
    final at = FocusManager.instance.primaryFocus?.context;
    if (at == null || !at.mounted) return false;
    at.visitAncestorElements((at) {
      typed = identical(at, context);
      return !typed &&
          at.widget is! OneFieldButton &&
          at.widget is! OneButton &&
          at.widget is! OneFloating;
    });
    return typed;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _typed);
}

/// The label and the texts of a field around [child]. The label has the accent colour while something [isTyped] in the
/// field. [gap] is the space below the label.
Widget oneField({
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool isGroup = false,
  bool isTyped = false,
  double gap = 0,
  required Widget child,
}) => RawInputDecorator(
  labelText: labelText,
  helperText: helperText,
  errorText: errorText == '' ? null : errorText,
  isError: errorText == '',
  required: required,
  enabled: enabled,
  focusNode: focusNode,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) => OneTypedFocus(
    hasFocus: isTyped && parts.focused,
    builder: (context, isTyped) => _frame(
      OneTheme.of(context),
      parts,
      showsLabel: showsLabel,
      isGroup: isGroup,
      isTyped: isTyped,
      gap: isGroup ? 12 : gap,
    ),
  ),
  child: child,
);

Widget _frame(
  OneThemeData theme,
  RawInputDecoratorDetails parts, {
  required bool showsLabel,
  required bool isGroup,
  required bool isTyped,
  required double gap,
}) {
  final c = theme.colors;
  final label = showsLabel ? parts.label : null;
  final error = parts.errorText;
  final helper = parts.helperText;
  final name = theme.textTheme.secondary.copyWith(
    color: !parts.enabled
        ? c.inkOff
        : isTyped && error == null && !parts.isError
        ? c.accentInk
        : c.inkMuted,
  );
  final note = name.copyWith(color: parts.enabled ? c.inkMuted : c.inkOff);
  Widget under(String words, Color? color) => Padding(
    padding: EdgeInsets.only(top: isGroup ? 12 : 6),
    child: ExcludeSemantics(
      child: oneWords(Text(words), style: note.copyWith(color: color)),
    ),
  );
  return _Frame(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null)
          oneWords(
            parts.required
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: label),
                      const ExcludeSemantics(child: Text(' *')),
                    ],
                  )
                : label,
            style: name,
          ),
        // A line of text brings the room over it; what has a box does not.
        if (label != null && gap > 0) SizedBox(height: gap),
        _Control(child: parts.control),
        if (error != null)
          under(error, c.danger)
        else if (helper != null && !parts.isError)
          under(helper, null),
      ],
    ),
  );
}

// A field, and the control in it: how far down the control begins is how high
// the name over it is.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

class _Control extends StatelessWidget {
  const _Control({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Keeps what a field opens away from the field's label and from the text below it.
class OneClearOfWords extends StatelessWidget {
  /// [child], away from the texts of the field.
  const OneClearOfWords({super.key, required this.side, required this.child});

  /// The side it opens on.
  final RawPopoverSide? side;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (:over, :under) = _words(context);
    return Padding(
      padding: switch (side) {
        RawPopoverSide.above => EdgeInsets.only(bottom: over),
        RawPopoverSide.below => EdgeInsets.only(top: under),
        _ => EdgeInsets.zero,
      },
      child: child,
    );
  }

  // How high the words over and under the control are that [context] opened
  // from.
  static ({double over, double under}) _words(BuildContext context) {
    RenderObject? control, frame;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is _Control) control ??= element.findRenderObject();
      if (widget is _Frame) frame = element.findRenderObject();
      return frame == null;
    });
    if ((control, frame) case (final RenderBox own, final RenderBox all)) {
      final over = own.localToGlobal(Offset.zero, ancestor: all).dy;
      return (over: over, under: all.size.height - over - own.size.height);
    }
    return (over: 0, under: 0);
  }
}
