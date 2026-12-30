import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/edge_fade.dart';
import '../glyphs.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'toast.dart';

/// Sizes of code and keys.
abstract final class _CodeMetrics {
  static const double lineHeight = 18;
  static const double kbdHeight = 20;
  static const double kbdPad = 5;
  static const double kbdType = 11;
}

/// A block of code, a command or a key, with a button that copies it. For the
/// changes to a file use [MinimalCodeBlock.lines].
///
/// Long lines scroll sideways, or continue on the next line with [wrap].
///
/// ```dart
/// MinimalCodeBlock('curl -X POST https://api.example.com/v1/orders', label: 'bash')
/// ```
class MinimalCodeBlock extends StatelessWidget {
  /// A block with [code].
  const MinimalCodeBlock(
    this.code, {
    super.key,
    this.label,
    this.copyable = true,
    this.onCopy,
    this.copiedMessage,
    this.wrap = false,
    this.textDirection,
    this.lineNumbers = false,
    this.style,
  }) : _lines = null;

  /// A block with [lines] that can be marked as added or removed. The copy
  /// button leaves out the removed ones.
  ///
  /// ```dart
  /// MinimalCodeBlock.lines(const [RawCodeLine('a'), RawCodeLine('b', change: RawLineChange.added)])
  /// ```
  MinimalCodeBlock.lines(
    List<RawCodeLine> lines, {
    super.key,
    this.label,
    this.copyable = true,
    this.onCopy,
    this.copiedMessage,
    this.wrap = false,
    this.textDirection,
    this.lineNumbers = false,
    this.style,
  }) : code = RawCodeLine.textOf(lines),
       _lines = lines;

  /// The code. For [MinimalCodeBlock.lines], without the removed lines.
  final String code;

  final List<RawCodeLine>? _lines;

  /// A label above the code, such as the language or a file name.
  final String? label;

  /// Whether it has a copy button.
  final bool copyable;

  /// Called after the code is copied.
  final VoidCallback? onCopy;

  /// The message after copying; [MinimalLocalizations.copied] when null.
  final String? copiedMessage;

  /// Whether a long line continues on the next one instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. For a text that
  /// isn't code, give the reader's.
  final TextDirection? textDirection;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Its style, over [MinimalComponentThemes.codeBlock]. `iconSize` and
  /// `iconColor` are for the copy button.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    showMinimalSnackBar(
      context,
      copiedMessage ?? MinimalLocalizations.of(context).copied,
      icon: const MinimalGlyph(RawGlyph.check),
    );
    onCopy?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([this.style, t.components.codeBlock], const {});
    // Code keeps the mono grid: a space is a full cell here, so
    // indentation lines up (the running-text mono's narrower word gap is
    // for dates and stamps).
    final grid = t.mono.copyWith(
      height: _CodeMetrics.lineHeight / t.mono.fontSize!,
      wordSpacing: 0,
    );
    final layered = so.textStyle;
    final style = (layered == null ? grid : grid.merge(layered)).copyWith(
      color: so.foregroundColor,
    );
    final room = so.paddingIn(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lines = _lines ?? RawCodeLine.of(code);
    final label = this.label;
    // One line of code's height at the text scale.
    final lineBox =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

    // Leave the copy action's corner clear when it floats over line 1.
    final clearCorner = label == null && copyable;
    final side = room == null
        ? MinimalSpacing.s12
        : (rtl ? room.right : room.left);
    final sideEnd = room == null
        ? MinimalSpacing.s12
        : (rtl ? room.left : room.right);
    final top =
        room?.top ?? (label == null ? MinimalSpacing.s12 : MinimalSpacing.s8);
    final bottom = room?.bottom ?? MinimalSpacing.s12;
    // On the end keyline: its target grows toward the start and down.
    final copy = copyable
        ? MinimalTapAlignment(
            alignment: AlignmentDirectional.centerEnd,
            child: MinimalIconButton(
              Icon(LucideIcons.copy, size: so.iconSize, color: so.iconColor),
              semanticLabel: MinimalLocalizations.of(context).copy,
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: () => _copy(context),
            ),
          )
        : null;

    final outline = so.outlineOr(t, RawCorner.small, t.shapes.small);
    Widget well(Widget body, {required bool focused}) => Container(
      width: double.infinity,
      constraints: so.boxConstraints(),
      foregroundDecoration: minimalFocusEdge(t, shown: focused, shape: outline),
      decoration: minimalFrame(
        outline,
        fill: so.backgroundColor ?? t.sunken,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
        shadows: so.lift(t, null),
      ),
      child: label != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: MinimalSpacing.s12,
                    end: MinimalSpacing.s4,
                    top: MinimalSpacing.s4,
                  ),
                  // As tall as the copy button's target: 28 at a
                  // pointer, a finger's 40 at a finger.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: MinimalChromeMetrics.controlSm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            upperCaseFor(
                              label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: label,
                            style: t.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ?copy,
                      ],
                    ),
                  ),
                ),
                body,
              ],
            )
          // The body spans the well, as under a caption band: a short
          // line starts at the left in every language rather than
          // hugging the start edge.
          : body,
    );
    // A changed line's tint runs from edge to edge; with none, a scrolling line
    // stops short of the copy action.
    final tinted = lines.any((line) => line.change != null);
    final aside = clearCorner && !wrap && !tinted ? MinimalSpacing.s40 : 0.0;
    return Semantics(
      container: true,
      label: MinimalLocalizations.of(context).code(label),
      child: RawCodeBlock(
        lines: lines,
        textStyle: style,
        numberStyle: TextStyle(color: t.textTertiary),
        lineNumbers: lineNumbers,
        wrap: wrap,
        textDirection: textDirection,
        rowColor: (change) => change == RawLineChange.added
            ? t.successSubtle
            : t.destructiveSubtle,
        signColor: (change) =>
            change == RawLineChange.added ? t.successText : t.destructiveText,
        padding: EdgeInsetsDirectional.fromSTEB(
          side,
          top,
          !clearCorner
              ? sideEnd
              : aside > 0
              ? 0
              : MinimalSpacing.s40,
          bottom,
        ).resolve(Directionality.of(context)),
        builder: (context, details, code) {
          final body = Padding(
            padding: EdgeInsetsDirectional.only(end: aside),
            // A line longer than the block fades at the well's edge, so it
            // reads as going on.
            child: wrap ? code : MinimalEdgeFade(child: code),
          );
          final framed = well(body, focused: details.isFocused);
          return label != null || copy == null
              ? framed
              // The copy action stands on the first line's middle, as it stands
              // on the caption band's. It floats over the whole block, rim and
              // all: inside the rim a finger's target stood a pixel past the
              // well's box, where no tap reaches. Never so high that its target
              // stands past the block's top.
              : Stack(
                  fit: StackFit.passthrough,
                  children: [
                    framed,
                    PositionedDirectional(
                      top: math.max(
                        t.hairline + top + lineBox / 2,
                        minimalTapTargetHeight(context) / 2,
                      ),
                      end: t.hairline + MinimalSpacing.s4,
                      child: FractionalTranslation(
                        translation: const Offset(0, -0.5),
                        child: copy,
                      ),
                    ),
                  ],
                );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('code', code))
      ..add(IntProperty('lines', _lines?.length, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        FlagProperty('copyable', value: copyable, ifFalse: 'copyable: false'),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onCopy', onCopy))
      ..add(StringProperty('copiedMessage', copiedMessage, defaultValue: null))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wrap'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'lineNumbers'),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A key of the keyboard, such as `K` or `Esc`, to show a shortcut. For several
/// keys use [MinimalKbd.chord], or [MinimalKbd.shortcut] for a shortcut of
/// Flutter.
///
/// ```dart
/// MinimalKbd.chord('⌘ K')
/// ```
class MinimalKbd extends StatelessWidget {
  /// The key [keyLabel].
  const MinimalKbd(this.keyLabel, {super.key, this.style});

  /// Several keys with spaces between them, such as `'⌘ ⇧ P'`.
  static Widget chord(String keys, {Key? key, MinimalStyle? style}) =>
      _Chord(keys, key: key, style: style);

  /// The keys of a Flutter shortcut, as the platform writes them: `⇧ ⌘ N` on a
  /// Mac, `Ctrl Shift N` elsewhere.
  ///
  /// ```dart
  /// MinimalKbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyK, meta: true))
  /// ```
  static Widget shortcut(
    MenuSerializableShortcut keys, {
    Key? key,
    MinimalStyle? style,
  }) => _Shortcut(keys, key: key, style: style);

  /// The key.
  final String keyLabel;

  /// Its style, over [MinimalComponentThemes.kbd].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The English name of [key], such as `Command` for `⌘`. For the app's
  /// language use [MinimalLocalizations.keyName].
  static String spokenName(String key) => _modifiers[key]?.$2 ?? key;

  static const Map<String, (IconData, String)> _modifiers = {
    '⌘': (LucideIcons.command, 'Command'),
    '⇧': (LucideIcons.arrowBigUp, 'Shift'),
    '⌥': (LucideIcons.option, 'Option'),
    '⌃': (LucideIcons.chevronUp, 'Control'),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.kbd], const {});
    final modifier = _modifiers[keyLabel];
    final ink = so.foregroundColor ?? t.mutedForeground;
    final type = so.text(
      t.mono.copyWith(fontSize: _CodeMetrics.kbdType).medium,
      ink,
    );
    final edge = so.sideColor;
    return Semantics(
      label: MinimalLocalizations.of(context).keyName(keyLabel),
      child: ExcludeSemantics(
        child: Container(
          constraints: so.boxConstraints(
            const BoxConstraints(
              minWidth: _CodeMetrics.kbdHeight,
              minHeight: _CodeMetrics.kbdHeight,
            ),
          ),
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(horizontal: _CodeMetrics.kbdPad),
          // The cap on the mark step: flat, a hairline all round. No light
          // falls on Minimal, so no edge is heavier than another.
          decoration: minimalFrame(
            so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
            fill: so.backgroundColor ?? t.muted,
            side:
                so.side ??
                (edge == null ? t.rule : t.rule.copyWith(color: edge)),
            shadows: so.lift(t, null),
          ),
          // Shrink to the label, centred in the cap's least square.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: modifier != null
                ? MinimalIcon(
                    modifier.$1,
                    size:
                        so.iconSize ??
                        MediaQuery.textScalerOf(context)
                            .scale(_CodeMetrics.kbdType),
                    color: so.iconColor ?? ink,
                  )
                : Text(
                    keyLabel,
                    style: type,
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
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
      ..add(StringProperty('keyLabel', keyLabel))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The keys of [MinimalKbd.chord].
class _Chord extends StatelessWidget {
  const _Chord(this.keys, {super.key, this.style});

  final String keys;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final caps = keys.split(' ').where((k) => k.isNotEmpty).toList();
    return Semantics(
      label: MinimalLocalizations.of(
        context,
      ).shortcut(caps.map(MinimalLocalizations.of(context).keyName).join(' ')),
      excludeSemantics: true,
      // A chord is a code: `⌘ K` reads left to right in every language.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in caps.indexed) ...[
            if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s2),
            MinimalKbd(key, style: style),
          ],
        ],
      ),
    );
  }
}

/// The keys of [MinimalKbd.shortcut].
class _Shortcut extends StatelessWidget {
  const _Shortcut(this.keys, {super.key, this.style});

  final MenuSerializableShortcut keys;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final caps = rawShortcutKeys(context, keys);
    return Semantics(
      label: MinimalLocalizations.of(context)
          .shortcut(rawShortcutLabel(context, keys, appleSymbols: false)),
      excludeSemantics: true,
      // Keys read left to right in every language, as a code does.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in caps.indexed) ...[
            if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s2),
            MinimalKbd(key, style: style),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MenuSerializableShortcut>('keys', keys));
  }
}
