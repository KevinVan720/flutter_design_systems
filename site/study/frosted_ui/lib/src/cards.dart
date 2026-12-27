part of '../stint_frosted.dart';

/// What an agent (or a person) put under a message. The same card stands on
/// Today as long as it waits for an answer.
class _MessageCard extends StatelessWidget {
  const _MessageCard(this.message, {this.bare = false});

  final Message message;

  /// Without a card of its own: on Today the row's card is around it, and an
  /// answer takes it away.
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final card = switch (message.card!) {
      CardKind.names => _NamesCard(message, leaves: bare),
      CardKind.plates => const _PlatesCard(),
      CardKind.print => _PrintCard(message),
      CardKind.intro => _IntroCard(message, leaves: bare),
      CardKind.brief => _BriefCard(message, leaves: bare),
      CardKind.hours => _HoursOf(_projectOf(context, message)),
      CardKind.week => const _WeekCard(),
      CardKind.plan => _PlanCard(message, leaves: bare),
      CardKind.entries => _EntriesCard(message, leaves: bare),
      CardKind.reminder => _ReminderCard(message, leaves: bare),
    };
    return bare || message.card == CardKind.plates
        ? card
        : FrostedCard(padding: const EdgeInsets.all(16), child: card);
  }

  // The hours a card shows are the project's whose room it is in.
  static String _projectOf(BuildContext context, Message message) {
    final crew = context.crew;
    for (final room in crew.rooms.values) {
      if (room.messages.contains(message)) return room.project!;
    }
    return 'guide';
  }
}

/// The answers under a card, or the answer that was given.
class _Answers extends StatelessWidget {
  const _Answers({required this.given, required this.children, this.onUndo});

  /// The answer in words; null while the buttons stand.
  final String? given;
  final VoidCallback? onUndo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FrostedSwap<String?>(
    value: given,
    builder: (context, given) => given == null
        ? Wrap(spacing: 8, runSpacing: 8, children: children)
        : _Settled(given, onUndo: onUndo),
  );
}

class _Settled extends StatelessWidget {
  const _Settled(this.text, {this.onUndo});
  final String text;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 32),
    child: Row(
      spacing: 8,
      children: [
        const FrostedWorkMark(state: RawWorkState.done, size: 18),
        Flexible(child: Text(text, style: context.quietStyle)),
        if (onUndo != null)
          FrostedButton.quiet(
            size: FrostedButtonSize.small,
            onPressed: onUndo,
            child: Text(context.crew.c.words.undo),
          ),
      ],
    ),
  );
}

/// Answers a question. On Today the question [leaves] with its answer, so the
/// way back comes in the message at the foot.
void _answer(
  BuildContext context,
  Message message,
  Answer answer,
  String said, {
  required bool leaves,
}) {
  final crew = context.crew..answer(message, answer);
  if (!leaves) return;
  FrostedToast.show(
    context,
    Text(said),
    actionLabel: Text(crew.c.words.undo),
    onAction: () => crew.askAgain(message),
  );
}

/// The two buttons of a question: [yes] and [no].
class _YesNo extends StatelessWidget {
  const _YesNo(
    this.message, {
    required this.leaves,
    required this.yes,
    required this.kept,
    this.no,
    this.undone,
  });

  final Message message;
  final bool leaves;

  /// The main button's words, and what is said once it was pressed.
  final String yes, kept;
  final String? no, undone;

  @override
  Widget build(BuildContext context) => _Answers(
    given: switch (message.answer) {
      Answer.kept => kept,
      Answer.undone => undone,
      _ => null,
    },
    onUndo: () => context.host.c.crew.askAgain(message),
    children: [
      FrostedButton(
        size: FrostedButtonSize.small,
        onPressed: () =>
            _answer(context, message, Answer.kept, kept, leaves: leaves),
        child: Text(yes),
      ),
      if (no != null)
        FrostedButton.glass(
          size: FrostedButtonSize.small,
          onPressed: () =>
              _answer(context, message, Answer.undone, undone!, leaves: leaves),
          child: Text(no!),
        ),
    ],
  );
}

class _NamesCard extends StatelessWidget {
  const _NamesCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    context.crew;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final body = context.type.bodySmall;
    final undone = message.answer == Answer.undone;
    Widget old(String s) => Text(
      s,
      style: body.copyWith(
        fontStyle: FontStyle.italic,
        color: undone ? context.ink.textPrimary : context.ink.textTertiary,
        decoration: undone ? null : TextDecoration.lineThrough,
      ),
    );
    Widget fresh(String s) => Text(
      s,
      style: body.copyWith(
        fontStyle: FontStyle.italic,
        color: undone ? context.ink.textTertiary : context.ink.success,
        decoration: undone ? TextDecoration.lineThrough : null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (plant, was, isNow)) in plantNames.indexed) ...[
          if (i > 0) const _Hairline(),
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 9, bottom: 9),
            child: wide
                ? Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(plant, style: context.rowStyle),
                      ),
                      Expanded(flex: 5, child: old(was)),
                      Expanded(flex: 5, child: fresh(isNow)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(plant, style: context.rowStyle),
                      Wrap(spacing: 10, children: [old(was), fresh(isNow)]),
                    ],
                  ),
          ),
        ],
        const SizedBox(height: 6),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Keep',
          kept: 'The new names stay',
          no: 'Put back',
          undone: 'The old names are back',
        ),
      ],
    );
  }
}

/// Three pictures to open, and the choice of one for the cover.
class _PlatesCard extends StatelessWidget {
  const _PlatesCard();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 10,
            children: [
              for (var i = 0; i < _plates.length; i++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: FrostedThumbnail(images: _plates, index: i),
                  ),
                ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Cover', style: context.quietStyle),
              FrostedToggleGroup<int>(
                semanticLabel: 'Cover',
                emptySelectionAllowed: true,
                selected: {?crew.cover},
                onSelectionChanged: (chosen) =>
                    crew.chooseCover(chosen.firstOrNull),
                segments: [
                  for (var i = 0; i < _plates.length; i++)
                    FrostedButtonSegment(i, Text('Plate ${7 + i}')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The files for the printer: a step that can't be taken back is slid, not
/// pressed.
class _PrintCard extends StatefulWidget {
  const _PrintCard(this.message);
  final Message message;

  @override
  State<_PrintCard> createState() => _PrintCardState();
}

class _PrintCardState extends State<_PrintCard> {
  bool sending = false, onItsWay = false;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, m = widget.message;
    final small = context.quietStyle;
    final step = switch (m.answer) {
      Answer.sent => 'sent',
      Answer.waiting => 'waiting',
      _ when sending => 'sending',
      Answer.approved => 'approved',
      _ => 'asked',
    };
    return FrostedSwap<String>(
      value: step,
      builder: (context, step) => switch (step) {
        'sent' => const _Settled(
          'Sent to Millrace Press. They confirm by noon.',
        ),
        'waiting' => Row(
          spacing: 10,
          children: [
            const FrostedWorkMark(state: RawWorkState.waiting, size: 18),
            Expanded(
              child: Text(
                'Asked the Trust. I come back when they answer.',
                style: small,
              ),
            ),
          ],
        ),
        'sending' => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              '24 pages and the map go to Millrace Press. You can’t take this '
              'back.',
              style: small,
            ),
            FrostedSlideToConfirm(
              label: 'Slide to send',
              workingLabel: 'Sending',
              doneLabel: 'Sent',
              icon: const Icon(LucideIcons.printer),
              onConfirm: () async {
                setState(() => onItsWay = true);
                await Future<void>.delayed(const Duration(milliseconds: 1400));
                crew.answer(m, Answer.sent);
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FrostedButton.quiet(
                size: FrostedButtonSize.small,
                onPressed: onItsWay
                    ? null
                    : () => setState(() => sending = false),
                child: const Text('Not yet'),
              ),
            ),
          ],
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 10,
              children: [
                FrostedIconMark(
                  const Icon(LucideIcons.printer),
                  hue: _hueOf(context, 'pin'),
                  size: FrostedMarkSize.small,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('24 pages and the map', style: context.rowStyle),
                      Text(
                        step == 'approved'
                            ? 'Plate 9 is approved'
                            : 'Plate 9 isn’t approved yet',
                        style: small,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FrostedButton(
                  size: FrostedButtonSize.small,
                  onPressed: () => setState(() => sending = true),
                  child: const Text('Send now'),
                ),
                if (step == 'asked')
                  FrostedButton.glass(
                    size: FrostedButtonSize.small,
                    onPressed: () => crew.askTheTrust(m),
                    child: const Text('Ask the Trust first'),
                  ),
              ],
            ),
          ],
        ),
      },
    );
  }
}

/// The introduction, with what goes and what comes in its place.
class _IntroCard extends StatelessWidget {
  const _IntroCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    context.crew;
    final colors = context.ink, settled = message.answer != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Introduction', style: context.type.titleMedium),
            Text(
              '${introductionWords.before} words, now '
              '${introductionWords.after}',
              style: context.quietStyle,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            style: context.type.bodyLarge.copyWith(height: 1.55),
            children: [
              for (final (cut, text) in introduction)
                if (!settled ||
                    cut == Cut.same ||
                    (cut == Cut.fresh) == (message.answer == Answer.kept))
                  TextSpan(
                    text: text,
                    style: settled
                        ? null
                        : switch (cut) {
                            Cut.same => null,
                            Cut.gone => TextStyle(
                              color: colors.textTertiary,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: colors.textTertiary,
                            ),
                            Cut.fresh => TextStyle(
                              color: colors.success,
                              backgroundColor: colors.successSubtle,
                            ),
                          },
                  ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Keep',
          kept: 'The short text stays',
          no: 'Put back',
          undone: 'The old text is back',
        ),
      ],
    );
  }
}

/// The workshops' brief, line by line.
class _BriefCard extends StatelessWidget {
  const _BriefCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final old = w
        .text(message.before ?? c.planOf('workshops').brief)
        .split('\n');
    final next = w.text(shorterWorkshopBrief).split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        FrostedCodeBlock.lines(
          [
            for (var i = 0; i < old.length; i++)
              if (i >= next.length || old[i] == next[i])
                RawCodeLine(old[i])
              else ...[
                RawCodeLine(old[i], change: RawLineChange.removed),
                RawCodeLine(next[i], change: RawLineChange.added),
              ],
          ],
          wrap: true,
          textDirection: Directionality.of(context),
          copyable: false,
          style: RawStyle.from(
            textStyle: context.type.bodyMedium.copyWith(height: 1.5),
          ),
        ),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Keep',
          kept: 'The project has the short brief',
          no: 'Leave it',
          undone: 'The brief stays as it was',
        ),
      ],
    );
  }
}

/// A project's hours: the bar in the teammates' colours, and who has how many.
class _HoursOf extends StatelessWidget {
  const _HoursOf(this.project, {this.people = false});
  final String project;

  /// Whether the teammates are listed with their pictures.
  final bool people;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c;
    final budget = c.planOf(project).budget, used = c.minutesOn(project);
    final left = budget - used, hours = crew.hoursBy(project);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 6,
          children: [
            Text(_hoursOf(used), style: context.type.titleLarge),
            Expanded(child: _Facts(['of ${_hoursOf(budget)}'])),
            Text(
              left >= 0 ? '${_hoursOf(left)} left' : '${_hoursOf(-left)} over',
              style: left >= 0
                  ? context.quietStyle
                  : context.quietStyle.copyWith(color: context.ink.danger),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FrostedTrack(
          size: FrostedTrackSize.small,
          label: c.words.hoursUsed,
          formatValue: (v) => _hoursOf(v.round()),
          bands: [
            for (final (who, minutes) in hours)
              FrostedBand(
                minutes,
                hue: _hueOf(context, who),
                name: crew.shortName(who),
              ),
            if (left > 0)
              FrostedBand(left, variant: FrostedBandVariant.left, name: 'Left'),
          ],
        ),
        const SizedBox(height: 12),
        if (people)
          for (final (who, minutes) in hours)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                spacing: 10,
                children: [
                  _Face(who, size: 28),
                  Expanded(
                    child: Text(
                      c.personName(who),
                      style: context.type.bodySmall.copyWith(
                        color: context.ink.textPrimary,
                      ),
                    ),
                  ),
                  _HueDot(who),
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(34),
                    child: Text(
                      _hoursOf(minutes),
                      textAlign: TextAlign.end,
                      style: context.type.bodySmall,
                    ),
                  ),
                ],
              ),
            )
        else
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final (who, minutes) in hours)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    _HueDot(who),
                    Text(
                      '${crew.shortName(who)} ${_hoursOf(minutes)}',
                      style: context.type.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _HueDot extends StatelessWidget {
  const _HueDot(this.who);
  final String who;

  @override
  Widget build(BuildContext context) {
    final hue = _hueOf(context, who);
    return SizedBox.square(
      dimension: 9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [hue.a, hue.b]),
        ),
      ),
    );
  }
}

/// Maya's week, day by day.
class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = crew.c.words;
    final days = crew.daysOf('maya');
    final names = RawWidgetsLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 6,
          children: [
            Text(
              w.duration(crew.weekOf('maya')),
              style: context.type.titleLarge,
            ),
            const Expanded(child: _Facts(['this week so far'])),
          ],
        ),
        FrostedBarChart(
          height: 150,
          label: 'Hours this week',
          current: studyToday.weekday - 1,
          labels: [for (var i = 0; i < 5; i++) names.formatShortWeekday(i + 1)],
          series: [
            FrostedChartSeries('Hours', [
              for (final minutes in days.take(5)) minutes / 60,
            ]),
          ],
          format: (hours) =>
              '${hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)}h',
        ),
      ],
    );
  }
}

/// Tasks an agent suggests: what, who and when, and one press to add them.
class _PlanCard extends StatelessWidget {
  const _PlanCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    context.crew;
    final plan = message.plan;
    final count = plan.length;
    final near = plan.every(
      (p) => p.due.difference(studyToday).inDays.abs() < 12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, planned) in plan.indexed) ...[
          if (i > 0) const _Hairline(),
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(near ? 44 : 60),
                  child: Text(
                    near
                        ? StintCrew.weekdayOf(planned.due)
                        : StintCrew.dayOf(planned.due),
                    style: context.quietStyle,
                  ),
                ),
                Expanded(child: Text(planned.title, style: context.rowStyle)),
                const SizedBox(width: 10),
                _Face(planned.who, size: 28),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Add $count tasks',
          kept: '$count tasks added',
        ),
      ],
    );
  }
}

/// Tuesday's two entries without a project: an agent's guess, to correct.
class _EntriesCard extends StatelessWidget {
  const _EntriesCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c;
    String time(int minutes) =>
        '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, entry) in looseEntries.indexed) ...[
          if (i > 0) const _Hairline(),
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 8),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.note, style: context.rowStyle),
                      Text(
                        '${time(entry.start)} to ${time(entry.end)}',
                        style: context.quietStyle,
                      ),
                    ],
                  ),
                ),
                if (message.answer == null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: _PickOne<String>(
                      label: 'Project of “${entry.note}”',
                      value: crew.entryProjects[i],
                      options: [
                        for (final p in c.projects) (p.id, c.projectName(p.id)),
                      ],
                      onChanged: (id) => crew.setEntry(i, id),
                    ),
                  )
                else
                  Text(
                    c.projectName(crew.entryProjects[i]),
                    style: context.quietStyle,
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Save both',
          kept: 'Both are in your timesheet',
        ),
      ],
    );
  }
}

/// A reminder to a teammate, to read and change before it goes.
class _ReminderCard extends StatelessWidget {
  const _ReminderCard(this.message, {required this.leaves});
  final Message message;
  final bool leaves;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (message.answer == null)
          FrostedTextArea(
            labelText: 'To Sam',
            value: crew.reminder,
            minLines: 2,
            onChanged: (text) => crew.reminder = text,
          )
        else
          Text(crew.reminder, style: context.type.bodyMedium),
        _YesNo(
          message,
          leaves: leaves,
          yes: 'Send',
          kept: 'Sent. It stands under the task, too.',
          no: 'Don’t send',
          undone: 'Not sent',
        ),
      ],
    );
  }
}
