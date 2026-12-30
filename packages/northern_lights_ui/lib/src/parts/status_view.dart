import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel shows when there is nothing in it or something went wrong, with buttons for what to do.
///
/// ```dart
/// AuroraStatusView(
///   icon: const AuroraIcon(AuroraIcons.folder),
///   title: const Text('No projects yet'),
///   message: const Text('Start one, or bring one in from a file.'),
///   actions: [
///     AuroraButton.primary(onPressed: start, child: const Text('New project')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class AuroraStatusView extends StatelessWidget {
  /// A view with [title].
  const AuroraStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = AuroraTone.neutral,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in a short sentence. For a screen reader it is a heading.
  final Widget title;

  /// More text below the title.
  final Widget? message;

  /// The icon above the title; null takes that of the [tone], which is none for a neutral one.
  final Widget? icon;

  /// What kind of message it is.
  final AuroraTone tone;

  /// The buttons, the main one first.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [AuroraThemeData.statusViewStyle]: the background and the colour of the icon, the text of the
  /// title and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final own = switch (tone) {
      AuroraTone.neutral => null,
      AuroraTone.success => AuroraIcons.success,
      AuroraTone.warning => AuroraIcons.warning,
      AuroraTone.danger => AuroraIcons.error,
    };
    final glyph = icon ?? (own == null ? null : AuroraIcon(own));
    final size = compact ? 40.0 : 52.0;
    final more = message;
    // A node of its own: heard with what is round it, its words would change
    // the group that holds them, and on the web a search field in that group
    // would lose the keyboard as they come.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Center(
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
                    AuroraFace(
                      fill: c.raised,
                      hairline: 0.09,
                      radius: compact ? 13 : 16,
                      reach: 0,
                      edge: tone == AuroraTone.danger ? c.danger : null,
                    ),
                    child: SizedBox.square(
                      dimension: size,
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: part.look.iconSize ?? (compact ? 18 : 22),
                            applyTextScaling: false,
                            color: part.iconInk(
                              tone == AuroraTone.neutral
                                  ? c.inkMuted
                                  : tone.of(c),
                            ),
                          ),
                          child: glyph,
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AuroraTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
