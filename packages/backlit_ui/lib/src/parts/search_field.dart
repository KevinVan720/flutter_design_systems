import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'text_field.dart';
import 'well.dart';

/// A field to search in: a magnifier before the words, and a button that
/// empties it once there are any.
///
/// ```dart
/// BacklitSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class BacklitSearchField extends StatefulWidget {
  /// A field to search in.
  const BacklitSearchField({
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

  /// Its text; its own when null.
  final TextEditingController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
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

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [BacklitThemeData.textFieldStyle]: the light under the
  /// caret, the face, the words, the corner and the padding.
  final BacklitStyle? style;

  @override
  State<BacklitSearchField> createState() => _BacklitSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _BacklitSearchFieldState extends State<BacklitSearchField> {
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
  void didUpdateWidget(BacklitSearchField old) {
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
    return BacklitTextField(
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
      style: widget.style,
      leading: BacklitTheme.glyph(context, RawGlyph.search),
      trailing: _empty || !widget.enabled
          ? null
          : BacklitFieldButton(
              icon: BacklitTheme.glyph(context, RawGlyph.clear),
              semanticLabel: words.clearButtonTooltip,
              onPressed: () {
                _text.clear();
                widget.onChanged?.call('');
              },
            ),
    );
  }
}
