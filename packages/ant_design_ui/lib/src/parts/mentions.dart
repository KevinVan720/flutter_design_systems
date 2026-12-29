import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'options.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, in
/// blue: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// AntMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: AntInput(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class AntMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const AntMentions({
    super.key,
    required this.triggers,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The look of the list over [AntThemeData.dropdownStyle]: the face, the
  /// words and the icons.
  final AntStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 240;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      gap: 4,
      pieceStyle: (mention) => TextStyle(color: c.primary.base),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: AntOptionsPiece(style: style, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: antRowPadding(AntPart(context, const [], const {})),
        child: Text(
          label,
          style: theme.textTheme.small.copyWith(color: c.textTertiary),
        ),
      ),
      loadingBuilder: antOptionsLoading,
      errorBuilder: (context, error) =>
          antOptionsFailed(context, error, style: style),
      optionBuilder: (context, option, states) => AntRow(
        label: Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        description: option.subtitle,
        states: antOptionStates(states),
        style: style,
        leading: option.leading,
        trailing: option.isList
            ? AntIcon(
                Directionality.of(context) == TextDirection.ltr
                    ? AntIcons.rightOutlined
                    : AntIcons.leftOutlined,
                size: 10,
              )
            : null,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('triggers', triggers.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
