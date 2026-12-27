part of 'crew.dart';

/// A question to ask an agent with one press: who answers, what is asked, and
/// the button's words.
typedef Offer = ({String agent, Wish wish, TeamText text});

typedef _Reply = ({
  List<TeamText> steps,
  TeamText words,
  CardKind? card,
  List<PlannedTask> plan,
});

/// What each agent can be asked for, in the order its words are looked for.
const _abilities = <String, List<Wish>>{
  'quill': [Wish.brief, Wish.intro, Wish.shorten, Wish.check, Wish.translate],
  'tally': [Wish.week, Wish.missing, Wish.hours],
  'pin': [Wish.draft, Wish.plan, Wish.remind],
};

/// The words that ask for it, in every language of Stint's, in small letters.
const _heardAs = <Wish, List<String>>{
  Wish.brief: ['brief', 'نبذة', '简介', 'descripci'],
  Wish.intro: ['intro', 'مقدمة', '引言'],
  Wish.shorten: ['short', 'اختصر', 'أقصر', 'اختصار', '短', 'acort', 'cort'],
  Wish.check: [
    ...['check', 'spell', 'راجع', 'مراجعة', 'إملاء', '检查', '错字'],
    ...['revis', 'ortograf'],
  ],
  Wish.translate: ['translat', 'ترجم', '翻译', 'traduc'],
  Wish.week: [
    ...['my week', 'add up', 'أسبوعي', 'اجمع', '这一周', '我这周', '汇总'],
    ...['mi semana', 'suma'],
  ],
  Wish.missing: ['missing', 'ناقصة', 'نواقص', '漏', 'falta'],
  Wish.hours: [
    ...['hour', 'left', 'budget', 'ساع', 'بقي', 'ميزانية', '工时', '小时'],
    ...['剩', '预算', 'hora', 'queda', 'presupuesto'],
  ],
  Wish.draft: [
    ...['draft', 'first tasks', 'المهام الأولى', 'اقتر', '草拟', '最初的任务'],
    ...['borrador', 'primeras tareas'],
  ],
  Wish.plan: [
    ...['plan', 'week', 'monday', 'خطة', 'خطط', 'خطّط', 'أسبوع', 'الاثنين'],
    ...['安排', '计划', '周', 'semana', 'lunes'],
  ],
  Wish.remind: ['remind', 'ذكر', 'ذكّر', '提醒', 'recu', 'avis'],
};

const _shortenIntro = (
  agent: 'quill',
  wish: Wish.intro,
  text: (
    'Make the introduction shorter',
    'اختصر المقدمة',
    '把引言改短',
    'Acorta la introducción',
  ),
);
const _hoursLeft = (
  agent: 'tally',
  wish: Wish.hours,
  text: (
    'How many hours are left?',
    'كم ساعة بقيت؟',
    '还剩多少工时？',
    '¿Cuántas horas quedan?',
  ),
);
const _planNextWeek = (
  agent: 'pin',
  wish: Wish.plan,
  text: (
    'Plan next week',
    'خطّط للأسبوع القادم',
    '安排下周',
    'Planifica la próxima semana',
  ),
);

/// Pin's plans for next week: the day after Sunday, the task and who does it.
const _nextWeek = <String, List<(int, TeamText, String)>>{
  'guide': [
    (
      0,
      (
        'Put the names on the map',
        'وضع الأسماء على الخريطة',
        '把名称标到地图上',
        'Poner los nombres en el mapa',
      ),
      'sam',
    ),
    (
      1,
      (
        'Choose the cover plate',
        'اختيار لوحة الغلاف',
        '选定封面图版',
        'Elegir la lámina de la cubierta',
      ),
      'maya',
    ),
    (
      2,
      (
        'Proofread the captions',
        'تدقيق الشروح',
        '校对说明文字',
        'Corregir las leyendas',
      ),
      'leo',
    ),
    (
      3,
      (
        'Order the paper for the map',
        'طلب ورق الخريطة',
        '订购地图用纸',
        'Pedir el papel para el mapa',
      ),
      'inez',
    ),
  ],
  'studio': [
    (
      0,
      (
        'Print the room signs',
        'طباعة لافتات الغرف',
        '打印房间标识',
        'Imprimir los carteles de las salas',
      ),
      'maya',
    ),
    (
      1,
      (
        'Walk the route with two guests',
        'تجربة المسار مع ضيفين',
        '带两位访客走一遍路线',
        'Recorrer la ruta con dos invitados',
      ),
      'sam',
    ),
    (
      2,
      (
        'Order bread and tea for forty',
        'طلب خبز وشاي لأربعين شخصًا',
        '订四十人的面包和茶',
        'Pedir pan y té para cuarenta',
      ),
      'inez',
    ),
    (
      4,
      (
        'Set out the prints in the entryway',
        'عرض المطبوعات في المدخل',
        '在入口处摆好版画',
        'Colocar los grabados en la entrada',
      ),
      'maya',
    ),
  ],
  'workshops': [
    (
      0,
      (
        'Write to the waiting list',
        'مراسلة قائمة الانتظار',
        '给候补的人写信',
        'Escribir a la lista de espera',
      ),
      'inez',
    ),
    (
      1,
      ('Choose the clay', 'اختيار الطين', '选陶土', 'Elegir la arcilla'),
      'noor',
    ),
    (
      3,
      (
        'Send the dates to the Arts Centre',
        'إرسال المواعيد إلى مركز الفنون',
        '把日期发给艺术中心',
        'Enviar las fechas al Centro Northgate',
      ),
      'maya',
    ),
  ],
};

const _firstTitles = <TeamText>[
  (
    'Talk through the brief',
    'مناقشة النبذة',
    '一起过一遍简介',
    'Repasar la descripción',
  ),
  ('Collect examples', 'جمع أمثلة', '收集参考', 'Reunir ejemplos'),
  (
    'Make a first version',
    'إعداد نسخة أولى',
    '做出初稿',
    'Hacer una primera versión',
  ),
  (
    'Show it to the client',
    'عرضها على العميل',
    '给客户看',
    'Enseñársela al cliente',
  ),
  ('Hand it over', 'تسليم العمل', '交付', 'Entregarla'),
];

const TeamText _orderedTasks = (
  'Put the tasks in order',
  'ترتيب المهام',
  '排好了任务顺序',
  'Tareas ordenadas',
);
const TeamText _readEntries = (
  'Read the entries of five people',
  'قراءة تسجيلات خمسة أشخاص',
  '看了五个人的记录',
  'Registros de cinco personas leídos',
);
const TeamText _addedUp = ('Added them up', 'جمعها', '加起来算了一下', 'Todo sumado');

extension StintTalk on StintCrew {
  /// What to ask in [talk], as long as it hasn't been asked there.
  List<Offer> offersIn(Talk talk) {
    if (talk.working) return const [];
    final own = talk.project;
    final offers = <Offer>[
      if (own == null) ...const [
        _shortenIntro,
        (
          agent: 'quill',
          wish: Wish.brief,
          text: (
            'Shorten the workshop brief',
            'اختصر نبذة الورش',
            '把工作坊的简介改短',
            'Acorta la descripción de los talleres',
          ),
        ),
        (
          agent: 'tally',
          wish: Wish.week,
          text: (
            'Add up my week',
            'اجمع ساعات أسبوعي',
            '汇总我这一周',
            'Suma mi semana',
          ),
        ),
        _hoursLeft,
        _planNextWeek,
        (
          agent: 'pin',
          wish: Wish.remind,
          text: (
            'Remind Sam about the walking route',
            'ذكّر سام بمسار المشي',
            '提醒萨姆步行路线的事',
            'Recuérdale a Sam la ruta a pie',
          ),
        ),
      ] else ...[
        if (own == 'guide') _shortenIntro,
        if (own == 'workshops')
          (
            agent: 'quill',
            wish: Wish.brief,
            text: const (
              'Shorten the brief',
              'اختصر النبذة',
              '把简介改短',
              'Acorta la descripción',
            ),
          ),
        _hoursLeft,
        if (_nextWeek.containsKey(own))
          _planNextWeek
        else
          (
            agent: 'pin',
            wish: Wish.draft,
            text: const (
              'Draft the first tasks',
              'اقترح المهام الأولى',
              '草拟最初的任务',
              'Prepara las primeras tareas',
            ),
          ),
      ],
    ];
    // What an agent has done here, however it was asked, isn't offered again.
    bool done(CardKind card) => talk.messages.any((m) => m.card == card);
    return [
      for (final offer in offers)
        if (talk.members.contains(offer.agent) &&
            !_asked.contains('${talk.id}/${offer.wish.name}') &&
            !(offer.wish == Wish.intro && done(CardKind.intro)) &&
            !(offer.wish == Wish.brief && done(CardKind.brief)))
          offer,
    ];
  }

  /// Asks one of [offersIn].
  Future<void> ask(Talk talk, Offer offer, {Duration? voice}) {
    _asked.add('${talk.id}/${offer.wish.name}');
    final agent = agentOf(offer.agent)!;
    return _tell(
      talk,
      talk.only == agent.id
          ? offer.text
          : inEveryLanguage((w) => w.askAgent(agent.name, w.text(offer.text))),
      agent: agent.id,
      wish: offer.wish,
      voice: voice,
    );
  }

  /// A message of Maya's; the agent it is for gets to work: the one she
  /// names, or the one the chat is with.
  Future<void> say(Talk talk, String text, {Duration? voice}) {
    final low = text.toLowerCase();
    return _tell(
      talk,
      TranslatedText.asEntered(text.trim()),
      agent: [
        for (final agent in agents)
          if (low.contains('@${agent.name.toLowerCase()}')) agent.id,
        if (talk.only case final only? when agentOf(only) != null) only,
      ].firstOrNull,
      voice: voice,
    );
  }

  Future<void> _tell(
    Talk talk,
    TeamText text, {
    required String? agent,
    Wish? wish,
    Duration? voice,
  }) async {
    _post(talk, Message('maya', now, text, isNew: true, voice: voice));
    _changed();
    if (agent == null) return;
    if (!talk.members.contains(agent)) talk.members.add(agent);
    final low = c.words.text(text).toLowerCase();
    final reply = _replyTo(
      wish ?? _wishIn(agent, low),
      talk.project ??
          [
            for (final p in c.projects)
              if (low.contains(c.projectName(p.id).toLowerCase())) p.id,
          ].firstOrNull ??
          'guide',
    );
    await StintCrew._wait(500);
    if (!_gone) await _reply(talk, agent, reply);
  }

  /// What [text] asks [agent] for; null when it can't tell.
  Wish? _wishIn(String agent, String text) {
    for (final wish in _abilities[agent]!) {
      if (_heardAs[wish]!.any(text.contains)) return wish;
    }
    return null;
  }

  Future<void> _reply(Talk talk, String agent, _Reply reply) {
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

  // The name of [project] in [w]'s language.
  String _nameIn(StintWords w, String project) =>
      w.text(c.everyProject.firstWhere((p) => p.id == project).name);

  _Reply _replyTo(Wish? wish, String project) => switch (wish) {
    Wish.brief => _shorterBrief(),
    Wish.shorten when project == 'workshops' => _shorterBrief(),
    Wish.intro || Wish.shorten => (
      steps: const [
        (
          'Read the introduction',
          'قراءة المقدمة',
          '读了引言',
          'Introducción leída',
        ),
        (
          'Looked at the Trust’s style notes',
          'مراجعة دليل أسلوب الصندوق',
          '看了基金会的写作说明',
          'Normas de estilo de la Fundación consultadas',
        ),
        (
          'Wrote a shorter version',
          'كتابة نسخة أقصر',
          '写了更短的版本',
          'Versión más corta escrita',
        ),
      ],
      words: inEveryLanguage((w) {
        final (:before, :after) = introductionLength(w);
        return w.shorterIntroduction(before, after);
      }),
      card: CardKind.intro,
      plan: const [],
    ),
    Wish.check || Wish.translate => _plain(inEveryLanguage((w) => w.whichText)),
    Wish.week => _maysWeek(),
    Wish.missing => (
      steps: const [
        _readEntries,
        ('Looked for gaps', 'البحث عن نواقص', '找了找遗漏', 'Huecos buscados'),
      ],
      words: inEveryLanguage(
        needs.any((n) => n is CardNeed && n.message.card == CardKind.entries)
            ? (w) => w.hoursMissing
            : (w) => w.noHoursMissing,
      ),
      card: null,
      plan: const [],
    ),
    Wish.hours => _budgetOf(project),
    Wish.draft => (
      steps: const [
        ('Read the brief', 'قراءة النبذة', '读了简介', 'Descripción leída'),
        (
          'Looked at two similar projects',
          'الاطلاع على مشروعين مشابهين',
          '看了两个类似的项目',
          'Dos proyectos parecidos consultados',
        ),
        _orderedTasks,
      ],
      words: inEveryLanguage((w) => w.firstPlan),
      card: CardKind.plan,
      plan: _firstTasks(project),
    ),
    Wish.plan => _weekPlan(project),
    Wish.remind => (
      steps: const [
        ('Looked for the task', 'البحث عن المهمة', '找到了任务', 'Tarea encontrada'),
        ('Wrote a reminder', 'كتابة تذكير', '写好了提醒', 'Recordatorio escrito'),
      ],
      words: inEveryLanguage((w) => w.remindSam(w.text(_walkingRoute.title))),
      card: CardKind.reminder,
      plan: const [],
    ),
    null => _plain(inEveryLanguage((w) => w.cantYet)),
  };

  Task get _walkingRoute => c.data.tasks.firstWhere(
    (t) => t.id == 'ST-102',
    orElse: () => c.data.tasks.first,
  );

  _Reply _plain(TeamText words) => (
    steps: const [
      ('Read your message', 'قراءة رسالتك', '读了你的消息', 'Mensaje leído'),
    ],
    words: words,
    card: null,
    plan: const [],
  );

  _Reply _shorterBrief() {
    final brief = c.planOf('workshops').brief;
    if (brief == shorterWorkshopBrief) {
      return _plain(
        inEveryLanguage((w) => w.briefIsShort(w.lengthOf(w.text(brief)))),
      );
    }
    return (
      steps: const [
        ('Read the brief', 'قراءة النبذة', '读了简介', 'Descripción leída'),
        (
          'Found what it says twice',
          'تحديد الجمل المكررة',
          '找出说了两遍的地方',
          'Repeticiones encontradas',
        ),
        (
          'Wrote a shorter one',
          'كتابة نبذة أقصر',
          '写了更短的',
          'Descripción más corta escrita',
        ),
      ],
      words: inEveryLanguage(
        (w) => w.shorterBrief(
          w.lengthOf(w.text(brief)),
          w.lengthOf(w.text(shorterWorkshopBrief)),
        ),
      ),
      card: CardKind.brief,
      plan: const [],
    );
  }

  _Reply _maysWeek() {
    final total = weekOf('maya'), goal = c.settings.weekTarget;
    return (
      steps: const [
        ('Read your entries', 'قراءة تسجيلاتك', '看了你的记录', 'Registros leídos'),
        _addedUp,
      ],
      words: inEveryLanguage((w) => w.weekAgainstGoal(total, goal)),
      card: CardKind.week,
      plan: const [],
    );
  }

  _Reply _budgetOf(String project) {
    final plan = c.planOf(project), budget = plan.budget;
    final used = c.minutesOn(project), left = budget - used;
    final weekly = c.weeksOf(project).lastOrNull?.minutes ?? 0;
    final String Function(StintWords w) words;
    if (left < 0) {
      words = (w) => w.overBudgetBy(used, budget);
    } else if (weekly == 0) {
      words = (w) => w.budgetUntouched(budget);
    } else {
      final last = addDays(studyToday, (left / weekly * 7).floor());
      final short = plan.end.difference(last).inDays;
      words = (w) => w.budgetLasts(left, budget, last, short: short);
    }
    return (
      steps: const [_readEntries, _addedUp],
      words: inEveryLanguage(words),
      card: CardKind.hours,
      plan: const [],
    );
  }

  _Reply _weekPlan(String project) {
    final plan = [
      for (final (day, title, who) in _nextWeek[project] ?? _nextWeek['guide']!)
        (title: title, who: who, due: addDays(mondayOf(studyToday), 7 + day)),
    ];
    return (
      steps: const [
        (
          'Read the open tasks',
          'قراءة المهام المفتوحة',
          '看了未完成的任务',
          'Tareas pendientes leídas',
        ),
        (
          'Checked who is in next week',
          'معرفة من يعمل الأسبوع القادم',
          '确认了下周谁在',
          'Quién está la semana que viene',
        ),
        _orderedTasks,
      ],
      words: inEveryLanguage(
        (w) => w.nextWeekPlan(plan.length, _nameIn(w, project)),
      ),
      card: CardKind.plan,
      plan: plan,
    );
  }

  /// The first tasks of a new project, spread over its days.
  List<PlannedTask> _firstTasks(String project) {
    final plan = c.planOf(project);
    final days = plan.end.difference(plan.start).inDays;
    return [
      for (final (i, title) in _firstTitles.indexed)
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
    _asked.add('${talk.id}/${Wish.draft.name}');
    await StintCrew._wait(700);
    if (!_gone) await _reply(talk, 'pin', _replyTo(Wish.draft, project));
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

  /// What the reminder to Sam says: Pin's words in the reader's language,
  /// until Maya changes them.
  String get reminder => _reminder ?? c.words.reminderToSam;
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
                title: planned.title,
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
        // Sent, it stays as it is, in the language it was written in.
        final text = _reminder ??= reminder;
        unawaited(c.comment(_walkingRoute.id, text));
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
      case CardKind.reminder when message.answer == Answer.kept:
        c.takeBackComment(_walkingRoute.id);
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
        Answer.waiting => (Stage.working, _waitingForTrust),
        Answer.approved => (Stage.needsYou, _approvedSendIt),
        null => (
          Stage.needsYou,
          message.card == CardKind.print ? _sendItNow : _keepNames,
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
