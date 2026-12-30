import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'text_field.dart';
import 'well.dart';

/// A field to search in: a pill with a magnifier before the words and a button
/// that empties it once there are any.
///
/// One that [isFloating] lies over the foot of a page, where the thumb is; it gets
/// longer while it is used.
///
/// With [showCancel] a button slides in beside it while it is used, which
/// empties it and leaves it, as at the top of a page.
///
/// ```dart
/// OneSearchField(
///   hintText: 'Search tasks',
///   onChanged: (words) => setState(() => query = words),
/// )
/// ```
///
/// {@category Inputs}
class OneSearchField extends StatefulWidget {
  /// A field to search in.
  const OneSearchField({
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
    this.showCancel = false,
    this.isFloating = false,
    this.trailing,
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

  /// Whether a button that ends the search stands beside it while it is used.
  final bool showCancel;

  /// Whether it lies over a page, with a shadow under it.
  final bool isFloating;

  /// What stands at its end while it is empty: a [OneFieldButton] to speak.
  final Widget? trailing;

  /// Its look over [OneThemeData.textFieldStyle]: the feel, the
  /// face, the words, the corner and the padding.
  final OneStyle? style;

  @override
  State<OneSearchField> createState() => _OneSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneSearchFieldState extends State<OneSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  bool _empty = true;
  bool _used = false;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'OneSearchField'));

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _empty = _text.text.isEmpty;
  }

  @override
  void didUpdateWidget(OneSearchField old) {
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
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  void _changed() {
    if (_text.text.isEmpty != _empty) setState(() => _empty = !_empty);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final field = OneFieldShape(
      height: widget.isFloating ? 53 : 51,
      floats: widget.isFloating,
      child: OneTextField(
        controller: _text,
        focusNode: _focus,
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
        leading: OneTheme.glyph(context, RawGlyph.search),
        trailing: _empty || !widget.enabled
            ? widget.trailing
            : OneFieldButton(
                icon: const OneClearMark(),
                semanticLabel: words.clearButtonTooltip,
                onPressed: _clear,
              ),
      ),
    );
    if (!widget.showCancel && !widget.isFloating) return field;
    if (widget.isFloating) {
      final grows = OneSprung(
        value: _used ? 340 : 243,
        motion: OneMotion.pill,
        builder: (context, width, child) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: child,
        ),
        child: field,
      );
      return _watched(
        // A page sees to its own foot.
        OneAtFoot.of(context) ? grows : OneKeepsClear(child: grows),
      );
    }
    return _watched(
      Row(
        children: [
          Expanded(child: field),
          OneSprung(
            value: _used || !_empty ? 1 : 0,
            motion: OneMotion.fold,
            builder: (context, t, child) => t <= 0.001
                ? const SizedBox.shrink()
                : ClipRect(
                    // Whole, it has room for its line of focus.
                    clipBehavior: t < 0.999 ? Clip.hardEdge : Clip.none,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: t.clamp(0.0, 1.0),
                      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                    ),
                  ),
            child: OneButton.text(
              onPressed: () {
                _clear();
                _focus.unfocus();
              },
              child: Text(words.cancelButtonLabel),
            ),
          ),
        ],
      ),
    );
  }

  // [child], told when something in it has the focus.
  Widget _watched(Widget child) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _used = has),
    child: child,
  );
}

/// The small grey disc with a cross that empties a field. Not exported.
class OneClearMark extends StatelessWidget {
  /// The disc.
  const OneClearMark({super.key});

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    final c = part.colors;
    return OneSurface(
      face: OneFace(fill: c.hint, radius: 9),
      child: SizedBox.square(
        dimension: 18,
        child: Center(
          child: OneIcon(
            OneIcons.close,
            size: 10,
            weight: 3.4,
            color: part.ground.cardColor(c),
            applyTextScaling: false,
          ),
        ),
      ),
    );
  }
}
