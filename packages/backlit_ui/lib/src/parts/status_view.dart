import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel says when it has nothing to show: what happened,
/// and what to do about it.
///
/// ```dart
/// BacklitStatusView(
///   icon: BacklitIcons.folder,
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     BacklitButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class BacklitStatusView extends StatelessWidget {
  /// A view that says [title].
  const BacklitStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = BacklitTone.neutral,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in a few words. A screen reader hears it as a heading.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// The icon over it; the [tone]'s own when null, none for a neutral one.
  final BacklitIconData? icon;

  /// What it says has happened.
  final BacklitTone tone;

  /// What can be done, the main one first.
  final List<Widget> actions;

  /// Whether it stands in a small place: a card, a list.
  final bool compact;

  /// Its look over [BacklitThemeData.statusViewStyle]: the icon's piece and colour, the title's words and the
  /// padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final glyph =
        icon ??
        switch (tone) {
          BacklitTone.neutral => null,
          BacklitTone.success => BacklitIcons.success,
          BacklitTone.warning => BacklitIcons.warning,
          BacklitTone.danger => BacklitIcons.error,
        };
    final size = compact ? 44.0 : 60.0;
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
                  BacklitFace(
                    fill: c.raised,
                    radius: size / 2,
                    touch: 0,
                    edge: tone == BacklitTone.danger ? c.danger : null,
                  ),
                  child: SizedBox.square(
                    dimension: size,
                    child: Center(
                      child: BacklitIcon(
                        glyph,
                        size: part.look.iconSize ?? (compact ? 20 : 26),
                        applyTextScaling: false,
                        color: part.iconInk(
                          tone == BacklitTone.neutral ? c.inkMuted : tone.of(c),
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
                const SizedBox(height: 8),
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
                  spacing: 14,
                  runSpacing: 14,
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
      ..add(EnumProperty<BacklitTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
