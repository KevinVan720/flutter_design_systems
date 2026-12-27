part of 'crew.dart';

const quill = Agent(
  id: 'quill',
  name: 'Quill',
  job: 'Texts',
  about: 'Shortens, checks and translates the texts of a project.',
  good: ['Shorten a text', 'Check spelling and names', 'Translate'],
);
const tally = Agent(
  id: 'tally',
  name: 'Tally',
  job: 'Hours and budgets',
  about: 'Adds up the hours, finds gaps and writes the weekly report.',
  good: ['Add up your week', 'Watch a budget', 'Find missing hours'],
);
const pin = Agent(
  id: 'pin',
  name: 'Pin',
  job: 'Plans and reminders',
  about: 'Plans the week, reminds people and sends files when you agree.',
  good: ['Plan a week', 'Draft a project’s tasks', 'Remind somebody'],
);

/// The studio's agents.
const agents = [quill, tally, pin];

DateTime _at(int daysAgo, int hour, int minute) =>
    atMinute(addDays(studyToday, -daysAgo), hour * 60 + minute);

List<Talk> _seedRooms() => [
  Talk(
    'guide',
    project: 'guide',
    members: ['leo', 'sam', 'noor', 'inez', 'quill', 'tally', 'pin'],
    unread: 2,
    messages: [
      Message(
        'leo',
        _at(0, 9, 12),
        'The captions are in. @Quill, please check the plant names against '
            'the county list.',
      ),
      Message(
        'quill',
        _at(0, 9, 14),
        'Three names were out of date. I put the current ones in.',
        work: AgentWork.over(const [
          'Read 36 captions',
          'Compared the names with the county list',
          'Changed 3 names in the captions',
        ], seconds: 48),
        card: CardKind.names,
      ),
      Message(
        'noor',
        _at(0, 9, 31),
        'Plates 7 to 9 are scanned. Which one for the cover?',
        card: CardKind.plates,
      ),
      Message(
        'sam',
        _at(0, 9, 40),
        'The footbridge. The path leads right to it.',
      ),
      Message(
        'inez',
        _at(0, 9, 52),
        'The printer needs the files for the proof by 4 today.',
      ),
      Message(
        'pin',
        _at(0, 9, 53),
        'The 24 pages and the map are ready for Millrace Press. The Trust '
            'hasn’t approved plate 9 yet. Shall I send them now, or ask the '
            'Trust first?',
        card: CardKind.print,
      ),
    ],
  ),
  Talk(
    'studio',
    project: 'studio',
    members: ['inez', 'sam', 'tally', 'pin'],
    messages: [
      Message(
        'inez',
        _at(1, 16, 20),
        'Forty people have said yes. Do we need a second table?',
      ),
      Message(
        'maya',
        _at(1, 16, 32),
        'Yes, by the entrance. @Pin, add it to Monday, please.',
      ),
      Message(
        'pin',
        _at(1, 16, 32),
        '“Set up a second table” is on Monday’s list, with Inez.',
      ),
      Message(
        'sam',
        _at(0, 8, 55),
        'Proof 3 of the map is in the files. The step-free route is on '
            'page 2.',
      ),
    ],
  ),
  Talk(
    'workshops',
    project: 'workshops',
    members: ['noor', 'inez', 'leo', 'sam', 'quill', 'tally', 'pin'],
    unread: 1,
    messages: [
      Message(
        'noor',
        _at(2, 11, 5),
        'The brief is too long for the leaflet. Can we get it down to half?',
      ),
      Message(
        'leo',
        _at(2, 11, 15),
        'It says a few things twice. That’s a good place to start.',
      ),
      Message(
        'inez',
        _at(0, 9, 20),
        'The first evening is full. Twelve people are on the waiting list.',
      ),
    ],
  ),
];

List<Talk> _seedChats() => [
  Talk(
    'tally',
    members: ['tally'],
    unread: 1,
    messages: [
      Message(
        'tally',
        _at(7, 16, 0),
        'The weekly report is with the team.',
        work: AgentWork.over(const [
          'Added up the week',
          'Compared it with the week before',
          'Sent the report to the team',
        ], seconds: 240),
      ),
      Message(
        'tally',
        _at(0, 9, 5),
        'Two entries from Tuesday have no project. My guess is below. Is it '
            'right?',
        card: CardKind.entries,
      ),
    ],
  ),
  Talk(
    'noor',
    members: ['noor'],
    messages: [
      Message(
        'noor',
        _at(0, 8, 52),
        'Can I borrow the light table this afternoon?',
      ),
      Message('maya', _at(0, 8, 54), 'Of course. It’s free from 2.'),
    ],
  ),
  Talk(
    'pin',
    members: ['pin'],
    messages: [
      Message(
        'pin',
        _at(1, 17, 45),
        'Three tasks are due tomorrow. “Proof the studio map” comes first: '
            'Sam needs it back by noon.',
      ),
    ],
  ),
  Talk(
    'chat-1',
    members: ['sam', 'inez'],
    messages: [
      Message(
        'inez',
        _at(1, 16, 40),
        'Who brings the trestles for the second table?',
      ),
      Message('sam', _at(1, 16, 44), 'I will, on Monday morning.'),
    ],
  ),
  Talk(
    'quill',
    members: ['quill'],
    messages: [
      Message(
        'maya',
        _at(2, 10, 2),
        'What is “Footbridge, 200 metres” in Spanish? It’s for the sign.',
      ),
      Message(
        'quill',
        _at(2, 10, 2),
        '“Pasarela, 200 m”. It fits on one line.',
        work: AgentWork.over(const [
          'Read the sign',
          'Translated it',
          'Measured the line',
        ], seconds: 6),
      ),
    ],
  ),
];

List<AtWork> _seedRuns() => [
  AtWork(
    'quill',
    'ST-141',
    studyMorning.subtract(const Duration(seconds: 131)),
    done: 24,
    of: 36,
  ),
  AtWork('tally', 'ST-144', studyMorning.subtract(const Duration(seconds: 38))),
];

extension on StintCrew {
  void _seedStages() {
    _stages.addAll({
      'ST-141': Stage.working,
      'ST-142': Stage.needsYou,
      'ST-143': Stage.needsYou,
      'ST-144': Stage.working,
    });
    _doing.addAll({
      'ST-141': 'Picture 24 of 36',
      'ST-142': 'Keep three new names?',
      'ST-143': 'Send it now?',
      'ST-144': 'Reading the entries',
    });
    _cards.addAll({'ST-142': CardKind.names, 'ST-143': CardKind.print});
  }
}

const _outcomes = <String, Outcome>{
  'ST-106': (
    ask: 'Send it to twelve people?',
    words:
        'The message to the twelve people is written. It lists 14 materials.',
    button: 'Send it',
    done: 'Sent to twelve people',
  ),
  'ST-107': (
    ask: 'Hang them in this order?',
    words:
        'Here is an order for the twelve signs: the gate first, the studio '
        'door last.',
    button: 'Keep the order',
    done: 'The order is in the files',
  ),
  'ST-109': (
    ask: 'Book the big room?',
    words: 'The big room is free on Thursday from 17:00 to 20:00.',
    button: 'Book it',
    done: 'The big room is booked',
  ),
  'ST-110': (
    ask: 'Nine things to pack?',
    words: 'Here is a list of nine things to pack for the table.',
    button: 'Keep the list',
    done: 'The list is in the files',
  ),
};

/// Names Quill changed: the plant, the old name and the current one.
const plantNames = <(String, String, String)>[
  ('Lesser celandine', 'Ranunculus ficaria', 'Ficaria verna'),
  (
    'Rosebay willowherb',
    'Epilobium angustifolium',
    'Chamaenerion angustifolium',
  ),
  ('Amphibious bistort', 'Polygonum amphibium', 'Persicaria amphibia'),
];

/// Tuesday's two entries without a project.
final looseEntries = <({DateTime date, int start, int end, String note})>[
  (
    date: addDays(studyToday, -3),
    start: 14 * 60 + 30,
    end: 15 * 60 + 15,
    note: 'Call with the Trust',
  ),
  (
    date: addDays(studyToday, -3),
    start: 16 * 60 + 10,
    end: 16 * 60 + 30,
    note: 'Poster corrections',
  ),
];

/// A stretch of a text before and after a change.
enum Cut { same, gone, fresh }

/// The guide's introduction, with what Quill takes out and puts in.
const introduction = <(Cut, String)>[
  (
    Cut.same,
    'This guide follows the River Wend for four miles, from the old mill at '
        'Northgate to the weir at Lower Fen. It ',
  ),
  (
    Cut.gone,
    'was written for people who would like to know the names of the plants '
        'they pass on the way, and also ',
  ),
  (Cut.fresh, 'is for people who want to know the plants they pass, and '),
  (Cut.same, 'for people who '),
  (Cut.gone, 'simply enjoy a quiet walk beside the water. '),
  (Cut.fresh, 'just like a quiet walk. '),
  (Cut.same, 'Each stop '),
  (Cut.gone, 'on the route '),
  (Cut.same, 'has a number'),
  (
    Cut.gone,
    ', and that same number can be found on the foldout map in the back '
        'pocket of the book',
  ),
  (Cut.same, '. '),
  (
    Cut.gone,
    'You do not need any special equipment for the walk, although a pair of '
        'waterproof boots is a good idea after rain. ',
  ),
  (
    Cut.fresh,
    'You’ll find it on the foldout map in the back. After rain, wear '
        'waterproof boots.',
  ),
];

int _wordsOf(String text) =>
    text.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;

int _introduction(Cut other) => _wordsOf(
  introduction
      .where((s) => s.$1 == Cut.same || s.$1 == other)
      .map((s) => s.$2)
      .join(),
);

/// How many words the introduction had, and has now.
final introductionWords = (
  before: _introduction(Cut.gone),
  after: _introduction(Cut.fresh),
);

Map<String, List<(String, Rule)>> _seedRules() => {
  'quill': [
    ('Read a project’s texts', Rule.always),
    ('Change a text', Rule.ask),
    ('Write to a client', Rule.never),
  ],
  'tally': [
    ('Read everyone’s hours', Rule.always),
    ('Give an entry a project', Rule.ask),
    ('Send the weekly report to the team', Rule.always),
    ('Change a budget', Rule.never),
  ],
  'pin': [
    ('Add tasks to the plan', Rule.ask),
    ('Remind teammates', Rule.ask),
    ('Send files to a printer', Rule.ask),
    ('Pay for anything', Rule.never),
  ],
};

Map<String, List<Routine>> _seedRoutines() => {
  'quill': [
    (name: 'Check new captions', when: 'When one is added', on: true),
    (name: 'Translate the signs', when: 'When a text is final', on: false),
  ],
  'tally': [
    (name: 'Weekly report', when: 'Fridays at 16:00', on: true),
    (name: 'Missing hours', when: 'Every day at 18:00', on: true),
  ],
  'pin': [
    (name: 'Plan the week', when: 'Mondays at 8:30', on: true),
    (name: 'Remind of deadlines', when: 'Two days before', on: true),
  ],
};

const _past = <String, List<PastWork>>{
  'quill': [
    (
      title: 'Checked the plant names',
      project: 'guide',
      when: 'Today, 48 s',
      steps: [
        'Read 36 captions',
        'Compared the names with the county list',
        'Changed 3 names in the captions',
      ],
    ),
    (
      title: 'Translated a sign',
      project: 'guide',
      when: 'Wednesday, 6 s',
      steps: ['Read the sign', 'Translated it', 'Measured the line'],
    ),
    (
      title: 'Checked the leaflet',
      project: 'workshops',
      when: 'Tuesday, 1 min',
      steps: ['Read four pages', 'Found two typing mistakes', 'Marked both'],
    ),
  ],
  'tally': [
    (
      title: 'Looked for missing hours',
      project: null,
      when: 'Yesterday, 1 min',
      steps: [
        'Read the entries of five people',
        'Found two from Tuesday without a project',
        'Asked Maya which project they belong to',
      ],
    ),
    (
      title: 'Wrote the weekly report',
      project: null,
      when: 'Nov 13, 4 min',
      steps: [
        'Added up the week',
        'Compared it with the week before',
        'Sent the report to the team',
      ],
    ),
  ],
  'pin': [
    (
      title: 'Got the files ready for the printer',
      project: 'guide',
      when: 'Today, 2 min',
      steps: [
        'Collected 24 pages and the map',
        'Checked the page sizes',
        'Saw that plate 9 isn’t approved',
      ],
    ),
    (
      title: 'Added a second table',
      project: 'studio',
      when: 'Thursday, 3 s',
      steps: ['Read Maya’s message', 'Added a task for Monday'],
    ),
  ],
};

/// Each teammate's share of the hours the team logged on a project, the one
/// with the most first: theirs is what the others leave.
const _shares = <String, Map<String, double>>{
  'guide': {'leo': .32, 'sam': .28, 'noor': .26, 'inez': .14},
  'studio': {'inez': .56, 'sam': .44},
  'workshops': {'noor': .45, 'inez': .35, 'leo': .13, 'sam': .07},
  'signs': {'leo': .55, 'sam': .45},
  'fair': {'inez': .52, 'noor': .48},
};

final _files = <String, List<ProjectFile>>{
  'guide': [
    (
      folder: 'Texts',
      name: 'Introduction',
      kind: FileKind.text,
      who: 'leo',
      at: _at(2, 15, 10),
    ),
    (
      folder: 'Texts',
      name: 'Captions',
      kind: FileKind.text,
      who: 'quill',
      at: _at(0, 9, 14),
    ),
    (
      folder: 'Map',
      name: 'Walking route',
      kind: FileKind.map,
      who: 'sam',
      at: _at(1, 17, 5),
    ),
    (
      folder: 'Map',
      name: 'Names on the map',
      kind: FileKind.sheet,
      who: 'sam',
      at: _at(3, 10, 30),
    ),
    (
      folder: 'Plates',
      name: 'Plate 7, reeds',
      kind: FileKind.plate,
      who: 'noor',
      at: _at(0, 9, 29),
    ),
    (
      folder: 'Plates',
      name: 'Plate 8, footbridge',
      kind: FileKind.plate,
      who: 'noor',
      at: _at(0, 9, 30),
    ),
    (
      folder: 'Plates',
      name: 'Plate 9, heron',
      kind: FileKind.plate,
      who: 'noor',
      at: _at(0, 9, 31),
    ),
  ],
  'studio': [
    (
      folder: 'Map',
      name: 'Studio map, proof 3',
      kind: FileKind.map,
      who: 'sam',
      at: _at(1, 17, 31),
    ),
    (
      folder: 'Guests',
      name: 'Guest list',
      kind: FileKind.sheet,
      who: 'inez',
      at: _at(2, 14, 0),
    ),
    (
      folder: 'Guests',
      name: 'Invitation',
      kind: FileKind.text,
      who: 'maya',
      at: _at(9, 11, 20),
    ),
  ],
  'workshops': [
    (
      folder: 'Texts',
      name: 'Leaflet',
      kind: FileKind.text,
      who: 'noor',
      at: _at(3, 16, 45),
    ),
    (
      folder: 'Lists',
      name: 'Materials',
      kind: FileKind.sheet,
      who: 'noor',
      at: _at(3, 12, 10),
    ),
    (
      folder: 'Lists',
      name: 'Waiting list',
      kind: FileKind.sheet,
      who: 'inez',
      at: _at(0, 9, 18),
    ),
  ],
};
