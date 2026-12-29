import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/lights.dart';
import '../light/patches.dart';
import '../light/program.dart';
import '../light/surface.dart' show auroraFocusLine;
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
/// for this word. What is chosen is one piece of the text, a small one lit
/// from below: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// Without light ([AuroraEffects.light] 0) a piece is a brighter grey.
///
/// ```dart
/// AuroraMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: AuroraTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class AuroraMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const AuroraMentions({
    super.key,
    required this.triggers,
    this.lightsOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colours of a piece, to tell people from commands; null: the theme's.
  final AuroraLights Function(RawMention mention)? lightsOf;

  /// The look of the list and of the pieces' light over
  /// [AuroraThemeData.mentionsStyle], and that over
  /// [AuroraThemeData.menuStyle]: the light, the face, the words and the
  /// icons.
  final AuroraStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final part = AuroraPart(context, [own], const {});
    final c = part.colors;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 10,
      pieceStyle: (mention) => TextStyle(color: c.ink),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => _Piece(
        colors: c,
        lights: lightsOf?.call(mention) ?? theme.lights,
        seed: _seedOf(mention.text),
        effects: part.effects,
        devicePixelRatio: dpr,
        isReady: AuroraProgram.programOrNull != null,
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => AuroraMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
            child: Padding(padding: const EdgeInsets.all(5), child: list),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = AuroraTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 4),
          child: Text(
            label,
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: auroraSearching,
      errorBuilder: auroraSearchFailed,
      optionBuilder: (context, option, states) => AuroraMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 16),
                child: AuroraTheme.glyph(context, RawGlyph.chevronEnd),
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
      ..add(ObjectFlagProperty.has('lightsOf', lightsOf))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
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

// Where a piece's colours begin: the same word has the same ones each time.
double _seedOf(String text) =>
    text.codeUnits.fold(0, (sum, unit) => (sum * 31 + unit) % 97).toDouble();

// A small grey piece behind its letters, lit from below.
@immutable
class _Piece extends Decoration {
  const _Piece({
    required this.colors,
    required this.lights,
    required this.seed,
    required this.effects,
    required this.devicePixelRatio,
    required this.isReady,
  });

  final AuroraColors colors;
  final AuroraLights lights;
  final double seed;
  final AuroraEffects effects;
  final double devicePixelRatio;
  // Whether the light can be drawn: a piece is drawn again once it can.
  final bool isReady;

  bool get isLit => isReady && effects.light! > 0;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PiecePainter(this);

  @override
  bool operator ==(Object other) =>
      other is _Piece &&
      other.colors == colors &&
      other.lights == lights &&
      other.seed == seed &&
      other.effects == effects &&
      other.devicePixelRatio == devicePixelRatio &&
      other.isReady == isReady;

  @override
  int get hashCode =>
      Object.hash(colors, lights, seed, effects, devicePixelRatio, isReady);
}

class _PiecePainter extends BoxPainter {
  _PiecePainter(this.piece);

  final _Piece piece;

  static final AuroraNumbers _numbers = AuroraNumbers();

  // One for each piece, by its place: a shader keeps the numbers it was last
  // given, and all the pieces of a text are in one picture.
  final Map<Rect, ui.FragmentShader> _shaders = {};
  static const _most = 64;

  ui.FragmentShader _shaderAt(Rect rect) {
    final shader =
        _shaders.remove(rect) ?? AuroraProgram.programOrNull!.fragmentShader();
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
    final radius = math.min(7.0, rect.shortestSide / 2);
    final c = piece.colors;
    if (!piece.isLit) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()..color = c.chosen,
      );
      return;
    }
    final shader = _shaderAt(rect);
    final effects = piece.effects;
    final fill = c.raised;
    final half = rect.width / 2 * 0.9;
    _numbers
      ..box(rect.center.dx, rect.center.dy, rect.width / 2, rect.height / 2)
      ..shape(radius, piece.devicePixelRatio, 1, light: !c.isDark)
      ..fill(fill.r, fill.g, fill.b, effects.light!)
      ..edge(0.12, 0, auroraFocusLine, 0)
      ..touch(0, 0, 0, 34)
      ..ring(0, 0, 0, 0)
      ..fall(effects.falloff!, effects.rise!)
      ..noClip()
      ..edges = 0
      ..rays = 0;
    auroraRays(
      _numbers,
      0,
      half,
      rect.height * 0.6 * math.max(effects.rise!, 0.05),
      piece.seed,
      0,
      0.2,
      0,
      auroraLinear(piece.lights),
    );
    _numbers
      ..head(0, 0, 0.9, below: true)
      ..hot(0, half * 0.42, 0.7, 0)
      ..hang(half, 0)
      ..write(shader);
    canvas.drawRect(
      rect.inflate(1),
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }
}
