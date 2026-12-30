import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'foot.dart';
import 'ring.dart';

/// How large a [WeButton] is.
///
/// {@category Actions}
enum WeButtonSize {
  /// 48 high and at least 184 wide: the action of a page or a sheet.
  large,

  /// 40 high and at least 184 wide.
  medium,

  /// 32 high, as wide as its words: in a row or a card.
  small,

  /// 28 high: beside small text.
  mini;

  double get _height => switch (this) {
    large => 48,
    medium => 40,
    small => 32,
    mini => 28,
  };

  double get _side => index < 2 ? 24 : 12;

  double get _room => switch (this) {
    large => 12,
    medium => 10,
    small => 6,
    mini => 4,
  };
}

enum _Kind { plain, primary, text }

/// A button: words on a quiet grey ground, in the middle of its place.
///
/// [WeButton.primary] is the one main action of a page, white on green, or on
/// red when it destroys something. [WeButton.text] is words alone in the
/// colour of a link. A large one is at least 184 wide and at most 280, however
/// wide the page is: only with [expand] it takes the whole width, as two beside
/// each other do.
///
/// At the foot of a [WeDialog] it is words in a cell, whatever its size.
///
/// While [loading] a ring turns before its words and a press does nothing.
///
/// ```dart
/// WeButton.primary(
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// {@category Actions}
class WeButton extends StatelessWidget {
  /// A second action, on grey.
  const WeButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.plain;

  /// The main action, on green.
  const WeButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words without a ground, as wide as they are.
  const WeButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = WeButtonSize.large,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called on a press; null turns the button off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The words.
  final Widget child;

  /// An icon before them.
  final Widget? icon;

  /// Whether it destroys something: red words, or a red ground for the main
  /// action.
  final bool isDestructiveAction;

  /// Whether its work goes on.
  final bool loading;

  /// How large it is.
  final WeButtonSize size;

  /// Whether it takes the whole width of its place.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.buttonStyle]: the ground, its edge, the words,
  /// the icon, the corner, the padding, the least size and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = WeTheme.of(context).buttonStyle;
    final layers = [style, _kind == _Kind.text ? weBoxlessStyle(base) : base];
    final press = onPressed;
    final button = RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      onLongPress: loading ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) =>
          WePressable(child: _face(context, WePart(context, layers, states))),
    );
    // At the foot of a dialog it fills its cell.
    if (WeFootScope.maybeOf(context)?.cells ?? false) return button;
    // In a column that stretches it keeps its own width, in the middle.
    return expand
        ? button
        : Align(widthFactor: 1, heightFactor: 1, child: button);
  }

  Widget _face(BuildContext context, WePart part) {
    final foot = WeFootScope.maybeOf(context);
    if (foot?.cells ?? false) return _cell(part);
    final c = part.colors;
    final primary = _kind == _Kind.primary;
    final off = part.isDisabled;
    final ink = part.ink(switch (_kind) {
      _Kind.primary => c.onAccent,
      _ when isDestructiveAction => c.danger,
      _Kind.plain => c.ink,
      _Kind.text => c.link,
    });
    final large = size.index < 2;
    final least = part.look.minimumSize;
    final type = part.type;
    final own = size == WeButtonSize.large ? type.label : type.smallLabel;
    final ring = WeRing(
      size: large ? 20 : 16,
      color: primary ? ink : c.inkMuted,
    );
    Widget words = child;
    if (loading && icon == null && !large) {
      // The words keep their room, so that a small button keeps its width.
      words = Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0, alwaysIncludeSemantics: true, child: child),
          ring,
        ],
      );
    } else if (loading || icon != null) {
      words = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ring else icon!,
          SizedBox(width: large && !loading ? 8 : 4),
          Flexible(child: child),
        ],
      );
    }
    final width =
        least?.width ??
        (large && _kind != _Kind.text
            // Beside another at the foot of a sheet it is narrower.
            ? (foot == null ? 184.0 : 136.0)
            : size._height);
    final mask = loading
        ? null
        : _kind == _Kind.text
        ? part.veil
        : part.mask;
    return part.surface(
      WeFace(
        fill: switch (_kind) {
          _Kind.text => const Color(0x00000000),
          _ when off => c.fill,
          _Kind.primary => isDestructiveAction ? c.danger : c.accent,
          _Kind.plain => c.fill,
        },
        veil: mask,
        radius: switch (size) {
          WeButtonSize.small => part.corners.small,
          WeButtonSize.mini => part.corners.tag,
          _ => part.corners.control,
        },
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: width,
          maxWidth: expand || !large ? double.infinity : math.max(280, width),
          minHeight: least?.height ?? size._height,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(horizontal: size._side, vertical: size._room),
          ),
          child: Center(
            widthFactor: expand ? null : 1,
            heightFactor: 1,
            // In a place lower than the button, a bar, the room round the words
            // gives way and not the words.
            child: OverflowBox(
              maxHeight: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: weWords(
                words,
                style: part.text(own, ink),
                icon: part.iconInk(ink),
                iconSize: part.look.iconSize ?? (large ? 20 : 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Words in a cell at the foot of a dialog.
  Widget _cell(WePart part) {
    final c = part.colors;
    final ink =
        part.look.foregroundColor ??
        (part.isDisabled
            ? c.inkFaint
            : isDestructiveAction
            ? c.danger
            : _kind == _Kind.primary
            ? c.link
            : c.inkHalf);
    return part.surface(
      WeFace(veil: loading ? null : part.veil, radius: 0, focusGap: -4),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? 64,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          ),
          child: Center(
            heightFactor: 1,
            child: weWords(
              loading || icon != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        if (loading)
                          WeRing(size: 20, color: c.inkMuted)
                        else
                          icon!,
                        Flexible(child: child),
                      ],
                    )
                  : child,
              style: part.text(part.type.label, ink),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? 20,
              textAlign: TextAlign.center,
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
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(EnumProperty<WeButtonSize>('size', size))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

enum _IconKind { plain, filled, primary }

/// A button that is an icon alone, as in the bar of a page: half as strong
/// while it is held.
///
/// [WeIconButton.filled] stands on a grey square with round corners,
/// [WeIconButton.primary] on a green one. With [isSelected] it is a toggle,
/// green while it is on.
///
/// ```dart
/// WeIconButton(
///   icon: const WeIcon(WeIcons.more),
///   semanticLabel: 'More',
///   onPressed: showActions,
/// )
/// ```
///
/// {@category Actions}
class WeIconButton extends StatelessWidget {
  /// The icon alone.
  const WeIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _IconKind.plain;

  /// On a grey square.
  const WeIconButton.filled({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _IconKind.filled;

  /// The main action, on a green square.
  const WeIconButton.primary({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _IconKind.primary,
       isSelected = null;

  final _IconKind _kind;

  /// The icon.
  final Widget icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// Whether its work goes on.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.iconButtonStyle]: the ground, its edge, the
  /// icon and its size, the corner, the least size and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = WeTheme.of(context).iconButtonStyle;
    final layers = [
      style,
      _kind == _IconKind.plain ? weBoxlessStyle(base) : base,
    ];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) =>
          WePressable(child: _square(WePart(context, layers, states))),
    );
  }

  Widget _square(WePart part) {
    final c = part.colors;
    final plain = _kind == _IconKind.plain;
    final primary = _kind == _IconKind.primary;
    var ink = part.iconInk(
      primary
          ? c.onAccent
          : isSelected ?? false
          ? c.accent
          : c.ink,
    );
    if (plain && part.isPressed && !part.isDisabled) {
      ink = ink.withValues(alpha: ink.a / 2);
    }
    final size = part.look.minimumSize ?? const Size.square(40);
    final glyph = part.look.iconSize ?? part.iconSize;
    return part.surface(
      WeFace(
        fill: plain
            ? const Color(0x00000000)
            : primary && !part.isDisabled
            ? c.accent
            : c.fill,
        veil: primary
            ? part.mask
            : plain && part.isPressed
            ? null
            : part.veil,
        radius: part.corners.control,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: size.width,
          minHeight: size.height,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: loading
              ? WeRing(size: 20, color: primary ? ink : c.inkMuted)
              : IconTheme.merge(
                  data: IconThemeData(color: ink, size: glyph),
                  // A letter for an icon is in its colour too.
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: icon,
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
