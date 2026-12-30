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
/// HyperStatusView(
///   icon: const HyperIcon(HyperIcons.folder),
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     HyperButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class HyperStatusView extends StatelessWidget {
  /// A view with [title].
  const HyperStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = HyperTone.neutral,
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
  final HyperTone tone;

  /// The buttons, the main one first.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [HyperThemeData.statusViewStyle]: the colour and the
  /// size of the icon, the text of the title and the space inside.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final own = switch (tone) {
      HyperTone.neutral => null,
      HyperTone.accent => HyperIcons.info,
      HyperTone.success => HyperIcons.success,
      HyperTone.warning => HyperIcons.warning,
      HyperTone.danger => HyperIcons.error,
    };
    final glyph = icon ?? (own == null ? null : HyperIcon(own));
    final more = message;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: part.padding(EdgeInsets.all(compact ? 16 : 28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: part.look.iconSize ?? (compact ? 44 : 64),
                    applyTextScaling: false,
                    color: part.iconInk(
                      tone == HyperTone.neutral
                          ? c.mark.withValues(
                              alpha: c.mark.a * (c.isDark ? 0.48 : 0.75),
                            )
                          : tone.of(c),
                    ),
                  ),
                  child: HyperIconWeight(weight: 1.4, child: glyph),
                ),
                SizedBox(height: compact ? 10 : 12),
              ],
              Semantics(
                header: true,
                child: DefaultTextStyle(
                  // Alone it is quiet; with more under it, it leads.
                  style: part.text(
                    compact
                        ? type.bodyStrong
                        : more == null
                        ? type.reading.copyWith(fontSize: 15, height: 20 / 15)
                        : type.title,
                    part.ink(
                      more != null || compact
                          ? c.ink
                          : c.isDark
                          ? c.ink.withValues(alpha: c.ink.a * 0.74)
                          : c.inkFaint,
                    ),
                  ),
                  textAlign: TextAlign.center,
                  child: title,
                ),
              ),
              if (more != null) ...[
                const SizedBox(height: 6),
                DefaultTextStyle(
                  style: type.secondary.copyWith(color: c.inkMuted),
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
      ..add(EnumProperty<HyperTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
