import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a panel shows when there is nothing in it or something went
/// wrong, with buttons for what to do.
///
/// ```dart
/// NothingStatusView(
///   icon: const NothingIcon(NothingIcons.folder),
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
  /// A view with [title].
  const NothingStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.picture,
    this.tone = NothingTone.neutral,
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

  /// A [NothingDotPicture] in place of the icon. A [compact] view shows the
  /// icon.
  final Widget? picture;

  /// What kind of message it is.
  final NothingTone tone;

  /// The buttons, the main one first.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [NothingThemeData.statusViewStyle]: the background and the
  /// colour of the icon, the text of the title and the space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).statusViewStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final own = switch (tone) {
      NothingTone.neutral => null,
      NothingTone.success => NothingIcons.success,
      NothingTone.warning => NothingIcons.warning,
      NothingTone.danger => NothingIcons.error,
    };
    final glyph = icon ?? (own == null ? null : NothingIcon(own));
    final faint = part.iconInk(
      tone == NothingTone.neutral ? c.inkFaint : tone.of(c),
    );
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
                if (compact) ...[
                  if (glyph != null) ...[
                    part.surface(
                      NothingFace(
                        fill: c.disc,
                        radius: math.min(13, part.corners.control),
                      ),
                      rim: false,
                      child: SizedBox.square(
                        dimension: 40,
                        child: Center(
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: part.look.iconSize ?? 18,
                              applyTextScaling: false,
                              color: part.iconInk(
                                tone == NothingTone.neutral
                                    ? c.inkMuted
                                    : tone.of(c),
                              ),
                            ),
                            child: glyph,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ] else if (picture == null && glyph != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: part.look.iconSize ?? 48,
                      applyTextScaling: false,
                      color: part.iconInk(
                        tone == NothingTone.neutral ? c.inkMuted : tone.of(c),
                      ),
                    ),
                    child: glyph,
                  ),
                  const SizedBox(height: 10),
                ] else if (picture != null) ...[
                  part.surface(
                    NothingFace(
                      fill: c.disc.withValues(alpha: 0),
                      line: c.line,
                      lineWidth: 2,
                      radius: 17,
                    ),
                    rim: false,
                    child: CustomPaint(
                      painter: _Corners(c.inkFaint),
                      child: SizedBox.square(
                        dimension: part.isCompact ? 100 : 117,
                        child: Center(
                          child: DefaultTextStyle.merge(
                            style: TextStyle(color: faint),
                            child: picture!,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(
                      compact
                          ? type.heading
                          : NothingTextTheme.sized(type.headline, 26),
                      part.ink(compact ? c.ink : c.inkMuted),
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
      ..add(EnumProperty<NothingTone>('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// A dot in each corner of the frame.
class _Corners extends CustomPainter {
  const _Corners(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final x in [12.0, size.width - 12]) {
      for (final y in [12.0, size.height - 12]) {
        canvas.drawCircle(Offset(x, y), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Corners old) => old.color != color;
}
