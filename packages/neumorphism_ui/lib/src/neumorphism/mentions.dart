// Mentions and commands in a text field: people after `@`, something to insert after `/`, chosen from a raised panel at
// the caret's line.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/panel.dart';
import 'helpers/searching.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`, something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a raised panel at that line. Typing on narrows it; the arrow keys and
/// Enter, Tab or a press choose, Escape closes it for this word. What is chosen is one piece of the text, tinted with
/// the pigment: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with their places in the text.
///
/// ```dart
/// NeumorphicMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: NeumorphicTextField(labelText: 'Comment', controller: comment))
/// ```
class NeumorphicMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const NeumorphicMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colour a piece is set in; null: the accent's for text.
  final Color Function(RawMention mention)? colorOf;

  /// The part's own style, over the theme's [NeumorphicThemeData.mentionsStyle] and then its
  /// [NeumorphicThemeData.menuStyle]: the panel's `fill`, `side`, outline and relief; its rows' `foreground` and
  /// `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// Holds the field.
  final Widget child;

  // The panel's width at the reader's normal text size.
  static const double _width = 304;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final over = style == null && t.mentionsStyle == null
        ? null
        : NeumorphicStyle.layered([style, t.mentionsStyle]);
    // A row's own share of the style: its outline and its size are the panel's.
    final row = over == null
        ? null
        : NeumorphicStyle(
            foregroundColor: over.foregroundColor,
            textStyle: over.textStyle,
            iconSize: over.iconSize,
          );
    return RawMentions(
      triggers: triggers,
      // The pointer's row and the keys' place are one, as in a field's own list.
      highlightFollowsPointer: true,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.pigmentTextOnTint,
        fontWeight: FontWeight.w600,
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: colorOf?.call(mention).withValues(alpha: .13) ?? c.wash,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: NeumorphicPanel(
          padding: const EdgeInsets.all(neumorphicMenuInset),
          style: over,
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        child: Text(label, style: t.textTheme.micro),
      ),
      loadingBuilder: neumorphicSearching,
      errorBuilder: (context, failure) => neumorphicSearchFailed(
        failure,
        list: const (panel: neumorphicMenuInset, row: 10),
      ),
      optionBuilder: (context, option, states) => NeumorphicPanelRow(
        label: Text(option.title),
        note: option.subtitle == null ? null : Text(option.subtitle!),
        icon: option.leading,
        iconRoom: 36,
        states: states,
        submenu: option.isList,
        reserveIconSpace: false,
        style: row,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(ObjectFlagProperty.has('colorOf', colorOf))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
