part of 'crew.dart';

/// A question to ask an agent with one press: the button's words, and who
/// answers.
typedef Offer = ({String agent, String text});

typedef _Reply = ({
  List<String> steps,
  String words,
  CardKind? card,
  List<PlannedTask> plan,
});

/// Pin's plans for next week: the day after Sunday, the task and who does it.
const _nextWeek = <String, List<(int, String, String)>>{
  'guide': [
    (0, 'Put the names on the map', 'sam'),
    (1, 'Choose the cover plate', 'maya'),
    (2, 'Proofread the captions', 'leo'),
    (3, 'Order the paper for the map', 'inez'),
  ],
  'studio': [
    (0, 'Print the room signs', 'maya'),
    (1, 'Walk the route with two guests', 'sam'),
    (2, 'Order bread and tea for forty', 'inez'),
    (4, 'Set out the prints in the entryway', 'maya'),
  ],
  'workshops': [
    (0, 'Write to the waiting list', 'inez'),
    (1, 'Choose the clay', 'noor'),
    (3, 'Send the dates to the Arts Centre', 'maya'),
  ],
};

extension StintTalk on StintCrew {
  /// What to ask in [talk], as long as it hasn't been asked there.
  List<Offer> offersIn(Talk talk) {
    if (talk.working) return const [];
    final own = talk.project;
    final offers = <Offer>[
      if (own == null)
        for (final offer in <Offer>[
          (agent: 'quill', text: 'Make the introduction shorter'),
          (agent: 'quill', text: 'Shorten the workshop brief'),
          (agent: 'tally', text: 'Add up my week'),
          (agent: 'tally', text: 'How many hours are left?'),
          (agent: 'pin', text: 'Plan next week'),
          (agent: 'pin', text: 'Remind Sam about the walking route'),
        ])
          if (talk.members.contains(offer.agent)) offer,
      if (own == 'guide')
        (agent: 'quill', text: 'Make the introduction shorter'),
      if (own == 'workshops') (agent: 'quill', text: 'Shorten the brief'),
      if (own != null) (agent: 'tally', text: 'How many hours are left?'),
      if (own != null)
        (
          agent: 'pin',
          text: _nextWeek.containsKey(own)
              ? 'Plan next week'
              : 'Draft the first tasks',
        ),
    ];
    // What an agent has done here, however it was asked, isn't offered again.
    bool done(CardKind card) => talk.messages.any((m) => m.card == card);
    return [
      for (final offer in offers)
        if (talk.members.contains(offer.agent) &&
            !_asked.contains('${talk.id}/${offer.text}') &&
            !(offer.text.contains('introduction') && done(CardKind.intro)) &&
            !(offer.text.contains('brief') && done(CardKind.brief)))
          offer,
    ];
  }

  /// Asks one of [offersIn].
  Future<void> ask(Talk talk, Offer offer, {Duration? voice}) {
    _asked.add('${talk.id}/${offer.text}');
    final text = offer.text;
    return say(
      talk,
      voice: voice,
      talk.only == offer.agent
          ? text
          : '@${agentOf(offer.agent)!.name}, '
                '${text[0].toLowerCase()}${text.substring(1)}',
    );
  }

  /// A message of Maya's; the agent it is for gets to work: the one she
  /// names, or the one the chat is with.
  Future<void> say(Talk talk, String text, {Duration? voice}) async {
    _post(talk, Message('maya', now, text.trim(), isNew: true, voice: voice));
    _changed();
    final low = text.toLowerCase();
    final agent = [
      for (final agent in agents)
        if (low.contains('@${agent.name.toLowerCase()}')) agent.id,
      if (talk.only case final only? when agentOf(only) != null) only,
    ].firstOrNull;
    if (agent == null) return;
    if (!talk.members.contains(agent)) talk.members.add(agent);
    final reply = _replyTo(agent, low, talk);
    await StintCrew._wait(500);
    if (_gone) return;
    final message = Message(
      agent,
      now,
      reply.words,
      work: AgentWork(reply.steps),
      card: reply.card,
      plan: reply.plan,
      isNew: true,
    );
    _post(talk, message);
    return start(message);
  }

  _Reply _replyTo(String agent, String text, Talk talk) {
    bool has(List<String> words) => words.any(text.contains);
    final project =
        talk.project ??
        [
          for (final p in c.projects)
            if (text.contains(c.projectName(p.id).toLowerCase())) p.id,
        ].firstOrNull ??
        'guide';
    return switch (agent) {
      'quill'
          when has(['brief']) || (project == 'workshops' && has(['short'])) =>
        _shorterBrief(),
      'quill' when has(['intro', 'short']) => (
        steps: const [
          'Read the introduction',
          'Looked at the Trust’s style notes',
          'Wrote a shorter version',
        ],
        words:
            '${introductionWords.after} words instead of '
            '${introductionWords.before}. The route, the map and the boots '
            'are still in.',
        card: CardKind.intro,
        plan: const [],
      ),
      'quill' when has(['translat', 'spanish', 'arabic', 'chinese']) => _plain(
        'Which text is it? Paste it here, or name the file.',
      ),
      'tally' when has(['my week', 'add up']) => _maysWeek(),
      'tally' when has(['hour', 'left', 'budget']) => _hoursLeft(project),
      'pin' when has(['draft', 'first tasks']) => (
        steps: const [
          'Read the brief',
          'Looked at two similar projects',
          'Put the tasks in order',
        ],
        words: 'Here is a first plan. You can change everything later.',
        card: CardKind.plan,
        plan: _firstTasks(project),
      ),
      'pin' when has(['plan', 'week', 'monday']) => () {
        final plan = [
          for (final (day, title, who)
              in _nextWeek[project] ?? _nextWeek['guide']!)
            (
              title: title,
              who: who,
              due: addDays(mondayOf(studyToday), 7 + day),
            ),
        ];
        return (
          steps: const [
            'Read the open tasks',
            'Checked who is in next week',
            'Put the tasks in order',
          ],
          words:
              '${_figures[plan.length]} tasks for ${c.projectName(project)}. '
              'Nobody has more than two on one day.',
          card: CardKind.plan,
          plan: plan,
        );
      }(),
      'pin' when has(['remind']) => (
        steps: const ['Looked for the task', 'Wrote a reminder'],
        words:
            '“${c.words.text(_walkingRoute.title)}” is due today. Shall I '
            'send Sam this?',
        card: CardKind.reminder,
        plan: const [],
      ),
      _ => _plain('I can’t do that yet. Try one of the suggestions below.'),
    };
  }

  Task get _walkingRoute => c.data.tasks.firstWhere(
    (t) => t.id == 'ST-102',
    orElse: () => c.data.tasks.first,
  );

  _Reply _plain(String words) => (
    steps: const ['Read your message'],
    words: words,
    card: null,
    plan: const [],
  );

  _Reply _shorterBrief() {
    final now = c.words.text(c.planOf('workshops').brief);
    final short = c.words.text(shorterWorkshopBrief);
    if (now == short) {
      return _plain('The brief is short already: ${_wordsOf(now)} words.');
    }
    return (
      steps: const [
        'Read the brief',
        'Found what it says twice',
        'Wrote a shorter one',
      ],
      words:
          '${_wordsOf(short)} words instead of ${_wordsOf(now)}. Dates and '
          'numbers are unchanged.',
      card: CardKind.brief,
      plan: const [],
    );
  }

  _Reply _maysWeek() {
    final total = weekOf('maya'), goal = c.settings.weekTarget;
    final rest = goal - total;
    return (
      steps: const ['Read your entries', 'Added them up'],
      words: rest > 0
          ? '${_length(total)} this week. ${_length(rest)} are left to your '
                'goal of ${_length(goal)}.'
          : '${_length(total)} this week. That is your goal of '
                '${_length(goal)}, and ${_length(-rest)} more.',
      card: CardKind.week,
      plan: const [],
    );
  }

  _Reply _hoursLeft(String project) {
    final used = c.minutesOn(project), plan = c.planOf(project);
    final left = plan.budget - used;
    final weekly = c.weeksOf(project).lastOrNull?.minutes ?? 0;
    final String words;
    if (left < 0) {
      words =
          '${_length(-left)} more than planned: ${_length(used)} of '
          '${_length(plan.budget)}. A bigger budget needs your word.';
    } else if (weekly == 0) {
      words = 'All ${_length(plan.budget)} are left. Nobody has started yet.';
    } else {
      final last = studyToday.add(Duration(days: (left / weekly * 7).floor()));
      words =
          '${_length(left)} of ${_length(plan.budget)} are left. At this '
          'week’s pace they last until ${StintCrew.dayOf(last)}'
          '${last.isBefore(plan.end) ? ', ${_span(plan.end.difference(last).inDays)} '
                    'before the end' : ''}.';
    }
    return (
      steps: const ['Read the entries of five people', 'Added them up'],
      words: words,
      card: CardKind.hours,
      plan: const [],
    );
  }

  static String _span(int days) => days < 2
      ? 'one day'
      : days < 14
      ? '$days days'
      : '${days ~/ 7} weeks';

  String _length(int minutes) => c.words.duration(minutes);

  static const _figures = ['No', 'One', 'Two', 'Three', 'Four', 'Five', 'Six'];

  /// The first tasks of a new project, spread over its days.
  List<PlannedTask> _firstTasks(String project) {
    final plan = c.planOf(project);
    final days = plan.end.difference(plan.start).inDays;
    const titles = [
      'Talk through the brief',
      'Collect examples',
      'Make a first version',
      'Show it to the client',
      'Hand it over',
    ];
    return [
      for (final (i, title) in titles.indexed)
        (
          title: title,
          who: plan.members[i % plan.members.length],
          due: _workday(addDays(plan.start, days * (i * 2 + 1) ~/ 10)),
        ),
    ];
  }

  static DateTime _workday(DateTime day) => switch (day.weekday) {
    DateTime.saturday => addDays(day, 2),
    DateTime.sunday => addDays(day, 1),
    _ => day,
  };

  /// Pin drafts the first tasks of a new project in its room.
  Future<void> _draft(String project) async {
    final talk = roomOf(project);
    _asked.add('${talk.id}/Draft the first tasks');
    await StintCrew._wait(700);
    if (_gone) return;
    final reply = _replyTo('pin', 'draft', talk);
    final message = Message(
      'pin',
      now,
      reply.words,
      work: AgentWork(reply.steps),
      card: reply.card,
      plan: reply.plan,
      isNew: true,
    );
    _post(talk, message);
    return start(message);
  }

  /// An agent works on its answer, step by step.
  Future<void> start(Message message) async {
    final work = message.work!, agent = message.who;
    final run = ++work._run;
    work
      ..stopped = false
      ..finished = false
      ..done = 0
      ..seconds = 0;
    _busy.add(agent);
    _changed();
    bool over() => _gone || work.stopped || run != work._run;
    for (var i = 0; i < work.steps.length; i++) {
      await StintCrew._wait(1500);
      if (over()) return;
      work
        ..done = i + 1
        ..seconds += 2;
      _changed();
    }
    await StintCrew._wait(400);
    if (over()) return;
    work.finished = true;
    _busy.remove(agent);
    _changed();
  }

  /// Stops an agent; [start] begins anew.
  void stop(Message message) {
    message.work!.stopped = true;
    _busy.remove(message.who);
    _changed();
  }

  /// The project each of Tuesday's two entries belongs to.
  List<String> get entryProjects => List.unmodifiable(_entryProjects);
  void setEntry(int i, String project) {
    _entryProjects[i] = project;
    _changed();
  }

  /// The plate chosen for the cover; null: none yet.
  int? get cover => _cover;
  void chooseCover(int? plate) {
    _cover = plate;
    _changed();
  }

  /// What the reminder to Sam says.
  String get reminder => _reminder;
  set reminder(String text) => _reminder = text;

  /// Answers the question on [message]'s card, and does what it says.
  void answer(Message message, Answer answer) {
    _takeBack(message);
    message.answer = answer;
    if (answer == Answer.kept || answer == Answer.sent) _carryOut(message);
    _moveTask(message);
    _changed();
  }

  /// Takes an answer back: the question stands again.
  void askAgain(Message message) {
    _takeBack(message);
    message.answer = null;
    _moveTask(message);
    _changed();
  }

  /// Pin asks the Trust, and comes back with its answer.
  Future<void> askTheTrust(Message message) async {
    answer(message, Answer.waiting);
    await StintCrew._wait(5200);
    if (_gone || message.answer != Answer.waiting) return;
    answer(message, Answer.approved);
  }

  Talk _talkOf(Message message) => [
    ...rooms.values,
    ...chats,
  ].firstWhere((talk) => talk.messages.contains(message));

  void _carryOut(Message message) {
    switch (message.card) {
      case CardKind.plan:
        final project = _talkOf(message).project ?? 'guide';
        message._added.addAll(
          c.addTasks([
            for (final planned in message.plan)
              (id) => Task(
                id: id,
                title: TranslatedText.asEntered(planned.title),
                notes: TranslatedText.asEntered(''),
                project: project,
                assignee: planned.who,
                due: planned.due,
                estimate: 60,
                priority: Priority.normal,
                labels: const {Label.planning},
                done: false,
                reminder: false,
                reminderMinute: 9 * 60 + 30,
                createdBy: message.who,
                created: now,
                edited: now,
              ),
          ]),
        );
      case CardKind.brief:
        message._before = c.planOf('workshops').brief;
        c.setBrief('workshops', shorterWorkshopBrief);
      case CardKind.entries:
        message._added.addAll(
          c.enter([
            for (final (i, e) in looseEntries.indexed)
              (
                date: e.date,
                start: e.start,
                end: e.end,
                project: _entryProjects[i],
                note: e.note,
              ),
          ]),
        );
      case CardKind.reminder:
        unawaited(c.comment(_walkingRoute.id, _reminder));
      case _:
    }
  }

  void _takeBack(Message message) {
    switch (message.card) {
      case CardKind.plan when message._added.isNotEmpty:
        c.deleteTasks(message._added);
      case CardKind.entries when message._added.isNotEmpty:
        c.unlog({...message._added});
      case CardKind.brief when message._before != null:
        c.setBrief('workshops', message._before!);
      case _:
    }
    message._added.clear();
    message._before = null;
  }

  // The task on the board goes where its question went.
  void _moveTask(Message message) {
    final ids = [
      for (final MapEntry(key: id, value: card) in _cards.entries)
        if (card == message.card) id,
    ];
    for (final id in ids) {
      final task = c.data.tasks.where((t) => t.id == id).firstOrNull;
      if (task == null) continue;
      final (stage, doing) = switch (message.answer) {
        Answer.waiting => (Stage.working, 'Waiting for the Trust'),
        Answer.approved => (Stage.needsYou, 'Plate 9 is approved. Send it?'),
        null => (
          Stage.needsYou,
          message.card == CardKind.print
              ? 'Send it now?'
              : 'Keep three new names?',
        ),
        _ => (Stage.done, null),
      };
      if (stage == Stage.done) {
        _finish(id);
        continue;
      }
      _doing[id] = doing!;
      _stages[id] = stage;
      if (task.done) c.changeTasks([id], done: false);
    }
  }
}
