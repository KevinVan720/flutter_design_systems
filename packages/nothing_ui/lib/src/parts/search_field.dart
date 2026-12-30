import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'text_field.dart';
import 'well.dart';

/// A field to search in: a pill without an edge, a magnifier before the words
/// and a button that empties it once there are any.
///
/// ```dart
/// NothingSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class NothingSearchField extends StatefulWidget {
  /// A field to search in.
  const NothingSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// Its name for a screen reader, where no [labelText] shows one; "Search" in
  /// the reader's language when null.
  final String? semanticLabel;

  /// Called with the text as it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [NothingThemeData.textFieldStyle]: the face, its
  /// edge, the words, the corner and the padding.
  final NothingStyle? style;

  @override
  State<NothingSearchField> createState() => _NothingSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingSearchFieldState extends State<NothingSearchField> {
  TextEditingController? _own;
  bool _empty = true;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void didUpdateWidget(NothingSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    (old.controller ?? _own)?.removeListener(_changed);
    if (widget.controller != null) {
      _own?.dispose();
      _own = null;
    }
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void dispose() {
    _text.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (_text.text.isEmpty != _empty) setState(() => _empty = !_empty);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final isCompact =
        NothingTheme.of(context).textTheme.density == NothingDensity.compact;
    return NothingTextField(
      controller: _text,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      hintText: widget.hintText,
      semanticLabel:
          widget.semanticLabel ??
          (widget.labelText == null ? words.searchFieldLabel : null),
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: RawStyle.layered([
        widget.style,
        NothingTheme.of(context).textFieldStyle,
        _pill(NothingTheme.of(context)),
      ]),
      // The sign is a little larger than one in a form.
      leading: IconTheme.merge(
        data: IconThemeData(size: isCompact ? 25 : 27),
        child: NothingTheme.glyph(context, RawGlyph.search),
      ),
      trailing: _empty || !widget.enabled
          ? null
          : NothingFieldButton(
              icon: NothingTheme.glyph(context, RawGlyph.clear),
              semanticLabel: words.clearButtonTooltip,
              onPressed: () {
                _text.clear();
                widget.onChanged?.call('');
              },
            ),
    );
  }

  static NothingStyle _pill(NothingThemeData theme) => NothingStyle(
    borderRadius: WidgetStatePropertyAll(
      theme.corners.control.isFinite
          ? BorderRadius.circular(theme.corners.control)
          : BorderRadius.circular(999),
    ),
    // Halfway between the words and the hint.
    iconColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? null
          : Color.lerp(theme.colors.inkMuted, theme.colors.ink, 0.53),
    ),
    sideColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? theme.colors.main
          : theme.colors.rim.withValues(alpha: 0),
    ),
    padding: WidgetStatePropertyAll(
      EdgeInsetsDirectional.fromSTEB(
        theme.textTheme.density == NothingDensity.compact ? 14 : 18,
        8,
        8,
        8,
      ),
    ),
  );
}
