import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../icons/weight.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel shows when there is nothing in it or something went
/// wrong, with buttons for what to do.
///
/// ```dart
/// OneStatusView(
///   icon: const OneIcon(OneIcons.folder),
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     OneButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class OneStatusView extends StatelessWidget {
  /// A view with [title].
  const OneStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = OneTone.neutral,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in a short sentence. For a screen reader it is a heading.
  final Widget title;

  /// More text below the title.
  final Widget? message;

  /// The icon above the title; null takes that of the [tone], which is none for
  /// a neutral one.
  final Widget? icon;

  /// What kind of message it is.
  final OneTone tone;

  /// The buttons, the main one first.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [OneThemeData.statusViewStyle]: the colour and the size of
  /// the icon, the text of the title and the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final own = switch (tone) {
      OneTone.neutral => null,
      OneTone.accent => OneIcons.info,
      OneTone.success => OneIcons.success,
      OneTone.warning => OneIcons.warning,
      OneTone.danger => OneIcons.error,
    };
    final glyph = icon ?? (own == null ? null : OneIcon(own));
    final more = message;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: part.padding(EdgeInsets.all(compact ? 16 : 28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: part.look.iconSize ?? (compact ? 36 : 44),
                    applyTextScaling: false,
                    color: part.iconInk(
                      tone == OneTone.neutral ? c.inkMuted : tone.of(c),
                    ),
                  ),
                  child: OneIconWeight(weight: 1.1, child: glyph),
                ),
                SizedBox(height: compact ? 8 : 12),
              ],
              Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: part.text(
                    compact
                        ? type.secondary
                        : type.body.copyWith(letterSpacing: 0.35),
                    part.ink(tone == OneTone.neutral ? c.inkSoft : c.ink),
                  ),
                  textAlign: TextAlign.center,
                  child: title,
                ),
              ),
              if (more != null) ...[
                SizedBox(height: compact ? 6 : 13),
                DefaultTextStyle(
                  style: (compact ? type.secondary : type.reading).copyWith(
                    color: c.inkMuted,
                    letterSpacing: 0,
                  ),
                  textAlign: TextAlign.center,
                  child: more,
                ),
              ],
              if (actions.isNotEmpty) ...[
                SizedBox(height: compact ? 14 : 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<OneTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
