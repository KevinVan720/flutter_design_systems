import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/caret.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart' show auroraEntry, auroraWellFace;

/// A small button at the end of a field: clear, show, open a calendar.
///
/// ```dart
/// AuroraTextField(
///   labelText: 'Address',
///   trailing: AuroraFieldButton(
///     icon: const AuroraIcon(AuroraIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class AuroraFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const AuroraFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// Its look over [AuroraThemeData.iconButtonStyle]: the light, the face and
  /// the icon.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: isSelected,
    selected: isSelected ?? false,
    builder: (context, states, _) => AuroraPressable(
      minSize: Size.square(
        RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30,
      ),
      child: auroraFieldKey(context, icon, states, style: style),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face of a small button in a field. Not exported.
Widget auroraFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  AuroraStyle? style,
}) {
  final part = AuroraPart(context, [
    for (final layer in [style, AuroraTheme.of(context).iconButtonStyle])
      auroraItemStyle(layer),
  ], states);
  final c = part.colors;
  return part.surface(
    AuroraFace(
      fill: part.isPlain && part.isPressed ? c.chosen : part.raisedOver,
      radius: 19,
      opacity: part.isOver ? 1 : 0,
    ),
    child: SizedBox.square(
      dimension: math.max(
        part.isTouch ? 34 : 28,
        MediaQuery.textScalerOf(context).scale(17) + 8,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(part.isOver ? c.ink : c.inkMuted),
            size: 17,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// The sunken box of a field that holds more than one line of text (a number
/// with its buttons, tags): brighter at its edge while something in it has the
/// focus, with the light under the caret of the [AuroraEntry] in it. Not
/// exported.
class AuroraWell extends StatefulWidget {
  /// A box round [child].
  const AuroraWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    this.onTap,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<AuroraStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether what is in it is wrong.
  final bool isError;

  /// Whether it is lit without the focus: a file is held over it.
  final bool active;

  /// The room inside.
  final EdgeInsetsGeometry padding;

  /// Called on a press on its empty room.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<AuroraWell> createState() => _AuroraWellState();
}

class _AuroraWellState extends State<AuroraWell> {
  final _WellCaret _caret = _WellCaret();
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_readFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_readFocus);
    _caret.dispose();
    super.dispose();
  }

  // Whether what is written in has the focus. A button in the box shows its own.
  void _readFocus() {
    var isIn = false;
    FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
      element,
    ) {
      if (element.widget is RawButton) return false;
      isIn = element == context;
      return !isIn;
    });
    if (isIn != _focused) setState(() => _focused = isIn);
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (_hovered) WidgetState.hovered,
      if (_focused || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = AuroraPart(context, widget.layers, states);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ??
            part.height + (part.isTouch ? 2 : 4),
      ),
      child: Padding(
        padding: part.padding(widget.padding),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: _WellScope(caret: _caret, child: widget.child),
        ),
      ),
    );
    return MouseRegion(
      cursor: widget.onTap == null || !widget.enabled
          ? MouseCursor.defer
          : SystemMouseCursors.text,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AuroraTouch(
        child: AuroraSurface(
          // Its own face shows the focus.
          states: states.difference(const {WidgetState.focused}),
          effects: part.effects,
          caret: widget.active ? null : _caret,
          face: auroraWellFace(part),
          child: widget.onTap == null
              ? box
              : GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: widget.enabled ? widget.onTap : null,
                  child: box,
                ),
        ),
      ),
    );
  }
}

class _WellScope extends InheritedWidget {
  const _WellScope({required this.caret, required super.child});

  final _WellCaret caret;

  @override
  bool updateShouldNotify(_WellScope old) => caret != old.caret;
}

// The caret of the entry in a well, passed on to the well's light.
class _WellCaret extends ChangeNotifier implements ValueListenable<Offset?> {
  ValueListenable<Offset?>? _of;
  bool _gone = false;

  void take(ValueListenable<Offset?> caret) {
    _of?.removeListener(notifyListeners);
    _of = caret..addListener(notifyListeners);
  }

  void leave(ValueListenable<Offset?> caret) {
    caret.removeListener(notifyListeners);
    if (_of == caret) _of = null;
  }

  @override
  void notifyListeners() {
    if (!_gone) super.notifyListeners();
  }

  @override
  Offset? get value => _of?.value;

  @override
  void dispose() {
    _gone = true;
    _of?.removeListener(notifyListeners);
    super.dispose();
  }
}

/// A line of typed text without a box of its own, for an [AuroraWell]. Not
/// exported.
class AuroraEntry extends StatefulWidget {
  /// A line for [controller].
  const AuroraEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.layers,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.enabled = true,
    this.minSize = Size.zero,
  });

  /// Its text.
  final TextEditingController controller;

  /// Its focus.
  final FocusNode focusNode;

  /// Its styles, the first wins.
  final List<AuroraStyle?> layers;

  /// The words while it is empty.
  final String? hintText;

  /// The on-screen keyboard.
  final TextInputType? keyboardType;

  /// What changes the text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the keyboard's done is pressed.
  final VoidCallback? onEditingComplete;

  /// Called with the text on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// The least room that takes a press for it.
  final Size minSize;

  @override
  State<AuroraEntry> createState() => _AuroraEntryState();
}

class _AuroraEntryState extends State<AuroraEntry> {
  final ScrollController _scroll = ScrollController();
  late AuroraCaret _caret = _follow();
  _WellCaret? _well;

  AuroraCaret _follow() =>
      AuroraCaret(controller: widget.controller, focusNode: widget.focusNode);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  void _moved() => _caret.update();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final well = context
        .dependOnInheritedWidgetOfExactType<_WellScope>()
        ?.caret;
    if (well == _well) return;
    _well?.leave(_caret);
    _well = well?..take(_caret);
  }

  @override
  void didUpdateWidget(AuroraEntry old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller &&
        old.focusNode == widget.focusNode) {
      return;
    }
    _well?.leave(_caret);
    _caret.dispose();
    _caret = _follow();
    _well?.take(_caret);
  }

  @override
  void dispose() {
    _well?.leave(_caret);
    _caret.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, widget.layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final words = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    return RawTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      scrollController: _scroll,
      style: words,
      cursorColor: part.colors.ink,
      cursorWidth: 1.5,
      builder: (context, details) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minSize.width,
          minHeight: widget.minSize.height,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: auroraEntry(
            details,
            part,
            words,
            hintText: widget.hintText,
            oneLine: true,
          ),
        ),
      ),
    );
  }
}

/// A part of an [AuroraWell] that is edited without a caret, a day or an hour:
/// the well's light stands under it while it is [active]. Not exported.
class AuroraWellSpot extends StatefulWidget {
  /// A place for the light under [child].
  const AuroraWellSpot({super.key, required this.active, required this.child});

  /// Whether the light stands here.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  State<AuroraWellSpot> createState() => _AuroraWellSpotState();
}

class _AuroraWellSpotState extends State<AuroraWellSpot> {
  final ValueNotifier<Offset?> _at = ValueNotifier(null);
  _WellCaret? _well;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final well = context
        .dependOnInheritedWidgetOfExactType<_WellScope>()
        ?.caret;
    if (well == _well) return;
    _well?.leave(_at);
    _well = well;
    _follow();
  }

  @override
  void didUpdateWidget(AuroraWellSpot old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _follow();
  }

  @override
  void dispose() {
    _well?.leave(_at);
    _at.dispose();
    super.dispose();
  }

  void _follow() {
    if (!widget.active) {
      _well?.leave(_at);
      return;
    }
    _well?.take(_at);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        _at.value = box.localToGlobal(box.size.center(Offset.zero));
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
