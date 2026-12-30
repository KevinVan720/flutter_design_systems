import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// The controller of the code in an [AntOtp].
///
/// {@category Inputs}
typedef AntOtpController = RawOtpController;

/// A field for a code that was sent to the user, with a box for each character.
///
/// A code from a message or from the clipboard fills all of them.
///
/// ```dart
/// AntOtp(labelText: 'Code from your mail', onCompleted: check)
/// ```
///
/// {@category Inputs}
class AntOtp extends StatelessWidget {
  /// A field for [length] characters.
  const AntOtp({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.size,
    this.variant,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The controller of the code; null creates one.
  final AntOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the code so far when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Whether the characters are shown as dots.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The size on a desktop; when null, that of its form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

  /// How the boxes look on a desktop; when null, as in the form.
  final AntFieldVariant? variant;

  /// The style of the boxes, over [AntThemeData.inputStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding`, `minimumSize` and
  /// `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final phone = theme.isMobile;
    final size = AntFormScope.sizeOf(context, this.size);
    final box = AntFormScope.variantOf(context, variant);
    final layers = antFieldLayers(
      style,
      theme.inputStyle,
      // A phone's always has its box.
      phone ? AntFieldVariant.outlined : box,
    );
    final wrong = errorText != null;
    final part = AntPart(context, layers, const {}, size: size);
    return antField(
      group: true,
      size: size,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: LayoutBuilder(
        builder: (context, room) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final gap = phone ? 0.0 : part.metrics.xs;
          final side = (phone ? 40 : part.height) * scale;
          final own = phone
              ? side
              : part.em * 0.93 * scale +
                    2 +
                    switch (part.size) {
                      AntSize.small => 4,
                      AntSize.middle => 8,
                      AntSize.large => 16,
                    };
          // The boxes grow narrower to fit; a phone's have a line round all.
          final most =
              (room.maxWidth - (phone ? 2 : gap * (length - 1))) / length;
          final wide = most < own ? most : own;
          return _Pointer(
            step: wide + gap,
            wide: wide,
            builder: (context, over) => RawOtpField(
              length: length,
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onCompleted: onCompleted,
              enabled: enabled,
              isError: wrong,
              obscureText: obscureText,
              autofocus: autofocus,
              semanticLabel: semanticLabel ?? labelText,
              // A code is read from left to right in every language.
              textDirection: TextDirection.ltr,
              layoutBuilder: (context, slots) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: gap,
                children: slots,
              ),
              slotBuilder: (context, slot) => phone
                  ? _cell(context, layers, slot, Size(wide, side))
                  : _slot(
                      context,
                      layers,
                      slot,
                      Size(wide, side),
                      size,
                      box,
                      isOver: slot.index == over,
                    ),
            ),
          );
        },
      ),
    );
  }

  AntPart _part(
    BuildContext context,
    AntLayers layers,
    RawOtpSlot slot,
    AntSize size, {
    bool isOver = false,
  }) => AntPart(context, layers, {
    if (slot.active && slot.focused) WidgetState.focused,
    if (isOver) WidgetState.hovered,
    if (slot.isError) WidgetState.error,
    if (!slot.enabled) WidgetState.disabled,
  }, size: size);

  Widget _slot(
    BuildContext context,
    AntLayers layers,
    RawOtpSlot slot,
    Size room,
    AntSize size,
    AntFieldVariant variant, {
    required bool isOver,
  }) {
    final part = _part(context, layers, slot, size, isOver: isOver);
    final active = part.isFocused && !part.isDisabled;
    final style = part.text(part.words, part.ink(part.inkOwn));
    return antUnderline(
      part,
      variant: variant,
      active: active,
      child: AntSurface(
        face: antFieldFace(part, variant: variant, active: active),
        child: SizedBox.fromSize(
          size: room,
          child: Center(
            child: slot.filled
                ? Text(
                    slot.obscured ? '•' : slot.character,
                    maxLines: 1,
                    style: style,
                  )
                : active
                ? _Caret(color: style.color!, width: 1, height: style.fontSize!)
                : null,
          ),
        ),
      ),
    );
  }

  // One cell of the phone's box: the line round them all is each one's share.
  Widget _cell(
    BuildContext context,
    AntLayers layers,
    RawOtpSlot slot,
    Size room,
  ) {
    final part = _part(context, layers, slot, AntSize.middle);
    final c = part.colors;
    final first = slot.index == 0, last = slot.index == length - 1;
    final radius = part.look.borderRadius?.resolve(TextDirection.ltr);
    final line = part.rimOr(
      part.isError
          ? c.error.base
          : slot.focused && slot.enabled
          ? c.primary.base
          : c.border,
    );
    final inner = BorderSide(color: part.look.sideColor ?? c.border);
    final round = Radius.circular(part.corner(8));
    final style = part.text(
      part.type.large.copyWith(fontSize: 18, height: 1),
      part.ink(c.text),
    );
    return antPale(
      part,
      CustomPaint(
        foregroundPainter: _Cell(
          line: line,
          inner: inner,
          first: first,
          last: last,
          corners: BorderRadius.horizontal(
            left: first ? radius?.topLeft ?? round : Radius.zero,
            right: last ? radius?.topRight ?? round : Radius.zero,
          ),
        ),
        child: RawClipRRect(
          borderRadius: BorderRadius.horizontal(
            left: first ? round : Radius.zero,
            right: last ? round : Radius.zero,
          ),
          child: ColoredBox(
            color: part.look.backgroundColor ?? c.container,
            child: Container(
              width: room.width + (first ? 1 : 0) + (last ? 1 : 0),
              height: room.height + 2,
              padding: EdgeInsets.only(
                left: first ? 1 : 0,
                right: last ? 1 : 0,
              ),
              child: Center(
                child: slot.filled
                    ? slot.obscured
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                color: style.color,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(dimension: 10),
                            )
                          : Text(slot.character, maxLines: 1, style: style)
                    : part.isFocused
                    ? _Caret(
                        color: c.primary.base,
                        width: 2,
                        height: style.fontSize! * 1.1,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Cell extends CustomPainter {
  const _Cell({
    required this.line,
    required this.inner,
    required this.first,
    required this.last,
    required this.corners,
  });

  final BorderSide line, inner;
  final bool first, last;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    // The outline of all, seen through this cell.
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final whole = Rect.fromLTRB(
      first ? 0 : -8,
      0,
      last ? size.width : size.width + 8,
      size.height,
    );
    canvas.drawRRect(
      corners.toRRect(whole).deflate(line.width / 2),
      line.toPaint(),
    );
    if (!last) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 1, 1, 1, size.height - 2),
        Paint()..color = inner.color,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Cell old) =>
      old.line != line ||
      old.inner != inner ||
      old.first != first ||
      old.last != last ||
      old.corners != corners;
}

// The text cursor of an empty box.
class _Caret extends StatefulWidget {
  const _Caret({
    required this.color,
    required this.width,
    required this.height,
  });

  final Color color;
  final double width, height;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> {
  Timer? _timer;
  bool _shows = true;

  @override
  void initState() {
    super.initState();
    if (EditableText.debugDeterministicCursor) return;
    _timer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => setState(() => _shows = !_shows),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.height,
    child: _shows ? ColoredBox(color: widget.color) : null,
  );
}

// Which of the boxes a pointer is on: each is [wide], one every [step].
class _Pointer extends StatefulWidget {
  const _Pointer({
    required this.step,
    required this.wide,
    required this.builder,
  });

  final double step, wide;
  final Widget Function(BuildContext context, int? over) builder;

  @override
  State<_Pointer> createState() => _PointerState();
}

class _PointerState extends State<_Pointer> {
  int? _over;

  void _moved(double? x) {
    final i = x == null ? null : x ~/ widget.step;
    final over = i == null || x! - i * widget.step > widget.wide ? null : i;
    if (over != _over) setState(() => _over = over);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (event) => _moved(event.localPosition.dx),
    onHover: (event) => _moved(event.localPosition.dx),
    onExit: (_) => _moved(null),
    child: widget.builder(context, _over),
  );
}
