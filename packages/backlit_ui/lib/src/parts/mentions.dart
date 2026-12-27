import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/lamps.dart';
import '../light/program.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'searching.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, in a small opening of
/// its own with light at its rim: one Backspace takes it, and it is copied as
/// its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// Without light ([BacklitEffects.light] 0) a piece stands on a raised panel.
///
/// ```dart
/// BacklitMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: BacklitTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class BacklitMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const BacklitMentions({
    super.key,
    required this.triggers,
    this.lampsOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The lamps of a piece, to tell people from commands; null: the theme's.
  final BacklitLamps Function(RawMention mention)? lampsOf;

  /// The look of the list and of the pieces' light over
  /// [BacklitThemeData.mentionsStyle], and that over
  /// [BacklitThemeData.menuStyle]: the light, the panel, the words and the
  /// icons.
  final BacklitStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final part = BacklitPart(context, [own], const {});
    final c = part.colors;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      gap: 10,
      pieceStyle: (mention) => TextStyle(color: c.ink),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => _Piece(
        colors: c,
        lamps: lampsOf?.call(mention) ?? theme.lamps,
        effects: part.effects,
        devicePixelRatio: dpr,
        isRtl: part.direction == TextDirection.rtl,
        isReady: BacklitProgram.programOrNull != null,
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => BacklitMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
            child: Padding(padding: const EdgeInsets.all(7), child: list),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = BacklitTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(13, 6, 13, 4),
          child: Text(
            label,
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: backlitSearching,
      errorBuilder: backlitSearchFailed,
      optionBuilder: (context, option, states) => BacklitMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 16),
                child: BacklitTheme.glyph(context, RawGlyph.chevronEnd),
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
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(ObjectFlagProperty.has('lampsOf', lampsOf))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final second = option.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (second != null)
          Text(
            second,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
      ],
    );
  }
}

// A piece's own opening behind its letters, with light at its rim.
@immutable
class _Piece extends Decoration {
  const _Piece({
    required this.colors,
    required this.lamps,
    required this.effects,
    required this.devicePixelRatio,
    required this.isRtl,
    required this.isReady,
  });

  final BacklitColors colors;
  final BacklitLamps lamps;
  final BacklitEffects effects;
  final double devicePixelRatio;
  final bool isRtl;
  // Whether the light can be drawn: a piece is drawn again once it can.
  final bool isReady;

  bool get isLit => isReady && effects.light! > 0;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PiecePainter(this);

  @override
  bool operator ==(Object other) =>
      other is _Piece &&
      other.colors == colors &&
      other.lamps == lamps &&
      other.effects == effects &&
      other.devicePixelRatio == devicePixelRatio &&
      other.isRtl == isRtl &&
      other.isReady == isReady;

  @override
  int get hashCode =>
      Object.hash(colors, lamps, effects, devicePixelRatio, isRtl, isReady);
}

class _PiecePainter extends BoxPainter {
  _PiecePainter(this.piece);

  final _Piece piece;

  static final BacklitNumbers _numbers = BacklitNumbers();
  static final BacklitEdges _none = BacklitEdges();

  // One for each piece, by its place: a shader keeps the numbers it was last
  // given, and all the pieces of a text are in one picture.
  final Map<Rect, ui.FragmentShader> _shaders = {};
  static const _most = 64;

  ui.FragmentShader _shaderAt(Rect rect) {
    final shader =
        _shaders.remove(rect) ?? BacklitProgram.programOrNull!.fragmentShader();
    _shaders[rect] = shader;
    if (_shaders.length > _most) {
      _shaders.remove(_shaders.keys.first)!.dispose();
    }
    return shader;
  }

  @override
  void dispose() {
    for (final shader in _shaders.values) {
      shader.dispose();
    }
    super.dispose();
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    final radius = math.min(8.0, rect.shortestSide / 2);
    final c = piece.colors;
    if (!piece.isLit) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()..color = c.raised,
      );
      return;
    }
    final shader = _shaderAt(rect);
    final up = piece.lamps.upper, low = piece.lamps.lower;
    final effects = piece.effects;
    _numbers
      ..lamps(
        [up.r, up.g, up.b, low.r, low.g, low.b],
        effects.upper!,
        effects.lower!,
      )
      ..box(rect.center.dx, rect.center.dy, rect.width / 2, rect.height / 2)
      ..shape(radius, piece.devicePixelRatio, 1, inside: true)
      ..wall(c.open.r, c.open.g, c.open.b, pale: !c.isDark)
      ..glow(0.6, math.min(8, rect.shortestSide * 0.35), 0, 1)
      ..touch(0, 0, 0, 22)
      ..run(0, 0, 1, rtl: piece.isRtl)
      ..level(0, 0, effects.light!, upward: false)
      ..noOutline(1)
      ..view(_none)
      ..write(shader);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }
}
