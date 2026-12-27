import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'cards.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// The questions nobody has answered, each to be answered on the spot.
class NeedsYou extends StatelessWidget {
  const NeedsYou({super.key, this.spot});

  /// Put on the first question, or on the line that says there is none.
  final GlobalKey? spot;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, needs = context.crew.needs, w = context.words;
    return kit.section(
      context,
      title: w.needsYou,
      trailing: needs.isEmpty ? null : kit.count(context, needs.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kit.rows<Need>(
            needs,
            keyOf: (need) => need.id,
            builder: (context, need) => KeyedSubtree(
              key: need.id == needs.firstOrNull?.id ? spot : null,
              child: _NeedRow(
                need,
                first: needs.isEmpty || needs.first.id == need.id,
                last: needs.isEmpty || needs.last.id == need.id,
              ),
            ),
          ),
          if (needs.isEmpty)
            Padding(
              key: spot,
              padding: EdgeInsets.symmetric(vertical: kit.down(10)),
              child: Settled(w.nothingNeedsYou),
            ),
        ],
      ),
    );
  }
}

/// Everybody at work right now, people and agents in one list; a press opens
/// what they are at.
class AtWorkNow extends StatelessWidget {
  const AtWorkNow({super.key});

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    return kit.section(
      context,
      title: w.atWorkNow,
      child: kit.rows<AtWork>(
        crew.atWork,
        keyOf: (now) => now.who,
        builder: (context, now) {
          final task = c.data.tasks.where((t) => t.id == now.task).firstOrNull;
          // Deleted, it has no row to leave with.
          if (task == null) return const SizedBox.shrink();
          return kit.row(
            context,
            leading: kit.face(context, now.who),
            title: w.text(task.title),
            facts: [
              crew.shortName(now.who),
              c.projectName(task.project),
              if (now.of case final of?) w.countOf(now.done!, of),
            ].join(w.dot),
            trailing: ValueListenableBuilder(
              valueListenable: crew.seconds,
              builder: (context, _, _) => Text(
                w.duration(
                  math.max(1, crew.now.difference(now.since).inMinutes),
                ),
                style: kit.text(context).small,
              ),
            ),
            onPressed: () => context.host.open(task),
          );
        },
      ),
    );
  }
}

/// What an agent asks, in its words or by the task it came back with.
String askOf(StintWords w, Need need) => switch (need) {
  TaskNeed(:final task) => w.text(task.title),
  CardNeed(:final message) => w.questionOn(message.card!),
};

class _NeedRow extends StatelessWidget {
  const _NeedRow(this.need, {required this.first, required this.last});

  final Need need;
  final bool first, last;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final need = this.need, phone = context.isPhone;
    final talk = switch (need) {
      CardNeed(:final talk) => talk,
      TaskNeed(:final task) => crew.roomOf(task.project),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first) kit.line(context),
        Padding(
          padding: EdgeInsets.only(
            top: kit.between(first ? 10 : 16),
            bottom: kit.between(last ? 2 : 16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: kit.along(12),
                children: [
                  kit.face(context, need.agent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: kit.down(1),
                      children: [
                        Text(askOf(w, need), style: kit.text(context).name),
                        Facts([
                          crew.shortName(need.agent),
                          // A chat is called by the agent's own name.
                          if (talk.isRoom) crew.titleOf(talk),
                          crew.stamp(need.at),
                        ]),
                      ],
                    ),
                  ),
                  kit.signButton(
                    context,
                    StudioSign.talks,
                    w.openTheTalkIn(crew.titleOf(talk)),
                    () => switch (talk.project) {
                      final project? => context.host.openRoom(project),
                      null => context.host.openTalk(talk.id),
                    },
                    hint: w.openTheTalk,
                    small: true,
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: phone ? 0 : kit.along(48),
                  top: kit.down(14),
                ),
                child: NeedBody(need),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
