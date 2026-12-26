import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel says when it has nothing to show: what happened,
/// and what to do about it.
///
/// ```dart
/// NothingStatusView(
///   icon: NothingIcons.folder,
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     NothingButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class NothingStatusView extends StatelessWidget {
  /// A view that says [title].
  const NothingStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = NothingTone.neutral,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in a few words. A screen reader hears it as a heading.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// The icon over it; the [tone]'s own when null, none for a neutral one.
  final NothingIconData? icon;

  /// What it says has happened.
  final NothingTone tone;

  /// What can be done, the main one first.
  final List<Widget> actions;

  /// Whether it stands in a small place: a card, a list.
  final bool compact;

  /// Its look over [NothingThemeData.statusViewStyle]: the icon's piece and colour, the title's words and the
  /// padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final glyph =
        icon ??
        switch (tone) {
          NothingTone.neutral => null,
          NothingTone.success => NothingIcons.success,
          NothingTone.warning => NothingIcons.warning,
          NothingTone.danger => NothingIcons.error,
        };
    final size = compact ? 40.0 : 52.0;
    final more = message;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: part.padding(EdgeInsets.all(compact ? 16 : 28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                part.surface(
                  NothingFace(fill: c.disc, radius: compact ? 13 : 16),
                  child: SizedBox.square(
                    dimension: size,
                    child: Center(
                      child: NothingIcon(
                        glyph,
                        size: part.look.iconSize ?? (compact ? 18 : 22),
                        applyTextScaling: false,
                        color: part.iconInk(
                          tone == NothingTone.neutral ? c.inkMuted : tone.of(c),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: compact ? 12 : 18),
              ],
              Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: part.text(
                    compact ? type.heading : type.title,
                    part.ink(c.ink),
                  ),
                  textAlign: TextAlign.center,
                  child: title,
                ),
              ),
              if (more != null) ...[
                const SizedBox(height: 6),
                DefaultTextStyle(
                  style: type.body.copyWith(color: c.inkMuted),
                  textAlign: TextAlign.center,
                  child: more,
                ),
              ],
              if (actions.isNotEmpty) ...[
                SizedBox(height: compact ? 14 : 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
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
      ..add(EnumProperty<NothingTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
