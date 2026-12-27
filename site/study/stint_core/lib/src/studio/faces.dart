import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWorkState;

import '../../stint_core.dart';
import 'kit.dart';
import 'studio.dart';

/// The people and agents of the studio, by ID.
final everybody = [
  for (final person in team) person.id,
  for (final agent in agents) agent.id,
];

/// Whom Maya can write to, the agents first.
final everybodyElse = [
  for (final agent in agents) agent.id,
  for (final person in team)
    if (person.id != 'maya') person.id,
];

/// A person's initials: the first letters of their first two names.
String initialsOf(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
    .join();

/// A talk's picture: its project's sign, the face it is with, or two faces.
class TalkFace extends StatelessWidget {
  const TalkFace(this.talk, {super.key, this.size = 36});

  final Talk talk;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    if (talk.project case final project?) {
      return kit.projectMark(context, project);
    }
    if (talk.only case final who?) return kit.face(context, who, size: size);
    if (talk.members.length < 2) return kit.face(context, 'maya', size: size);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: 0,
            end: 0,
            child: kit.face(context, talk.members[1], size: size * .68),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            bottom: 0,
            start: 0,
            child: kit.face(context, talk.members[0], size: size * .68),
          ),
        ],
      ),
    );
  }
}

/// [text] with the teammates named in it set apart, an agent in the colour
/// [colorOf] gives it.
InlineSpan namedIn(
  String text, {
  required TextStyle style,
  required Color? Function(String who) colorOf,
}) {
  // A name counts in each language: what was typed stays as it was.
  final ids = {
    for (final p in team)
      for (final language in StintLanguage.values)
        StintWords(language).firstName(p.name.inLanguage(language)): p.id,
    for (final a in agents) a.name: a.id,
  };
  final names = RegExp('@(${ids.keys.map(RegExp.escape).join('|')})');
  final spans = <InlineSpan>[];
  var from = 0;
  for (final m in names.allMatches(text)) {
    if (m.start > from) {
      spans.add(TextSpan(text: text.substring(from, m.start)));
    }
    spans.add(
      TextSpan(
        text: m[0],
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: colorOf(ids[m[1]]!),
        ),
      ),
    );
    from = m.end;
  }
  spans.add(TextSpan(text: text.substring(from)));
  return TextSpan(style: style, children: spans);
}

/// A quiet line of facts, one after the other.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key, this.maxLines});

  final List<String> facts;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    facts.where((f) => f.isNotEmpty).join(context.words.dot),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: context.kit.text(context).quiet,
  );
}

/// What was settled, after its mark, with the way back.
class Settled extends StatelessWidget {
  const Settled(this.text, {super.key, this.onUndo});

  final String text;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: kit.down(32)),
      child: Row(
        spacing: kit.along(8),
        children: [
          kit.state(RawWorkState.done, size: 18),
          Flexible(child: Text(text, style: kit.text(context).quiet)),
          if (onUndo != null)
            kit.button(
              context,
              context.words.undo,
              onUndo,
              act: StudioAct.quiet,
              small: true,
            ),
        ],
      ),
    );
  }
}

/// Lines under each other with a rule between them.
class Lines extends StatelessWidget {
  const Lines(this.lines, {super.key});

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, line) in lines.indexed) ...[
        if (i > 0) context.kit.line(context),
        line,
      ],
    ],
  );
}

/// The steps an agent took, one under the other.
class StepLine extends StatelessWidget {
  const StepLine(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return Row(
      spacing: kit.along(8),
      children: [
        kit.sign(StudioSign.check, size: 14, color: kit.text(context).faint),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// A column in the middle of the page, no wider than is easy to read.
class Measured extends StatelessWidget {
  const Measured({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: child,
    ),
  );
}

/// Two columns where the page is wide enough, else one.
class TwoColumns extends StatelessWidget {
  const TwoColumns(this.first, this.second, {super.key});

  final List<Widget> first, second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final kit = context.kit, gap = context.isPhone ? 14.0 : 20.0;
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.down(gap),
        children: children,
      );
      if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 760) {
        return column([...first, ...second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.along(gap),
        children: [
          Expanded(child: column(first)),
          Expanded(child: column(second)),
        ],
      );
    },
  );
}

/// How wide the widest of [words] is in [style], but no less than [least] at
/// the reader's text size: the width of a column of days or hours. [gap] is
/// the room after it.
double widestOf(
  BuildContext context,
  Iterable<String> words,
  TextStyle style, {
  required double least,
  double gap = 0,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  return [
    scaler.scale(least),
    for (final word in words)
      TextPainter.computeWidth(
            text: TextSpan(text: word, style: style),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          ).ceilToDouble() +
          gap,
  ].reduce(math.max);
}
