part of 'crew.dart';

const quill = Agent(
  id: 'quill',
  name: 'Quill',
  job: ('Texts', 'النصوص', '文字', 'Textos'),
  about: (
    'Shortens, checks and translates the texts of a project.',
    'يختصر نصوص المشروع ويراجعها ويترجمها.',
    '缩短、检查和翻译项目里的文字。',
    'Acorta, revisa y traduce los textos de un proyecto.',
  ),
  good: [
    (Wish.intro, ('Shorten a text', 'اختصار نص', '缩短一段文字', 'Acortar un texto')),
    (
      Wish.check,
      (
        'Check spelling and names',
        'مراجعة الإملاء والأسماء',
        '检查错字和名称',
        'Revisar ortografía y nombres',
      ),
    ),
    (Wish.translate, ('Translate', 'ترجمة', '翻译', 'Traducir')),
  ],
);
const tally = Agent(
  id: 'tally',
  name: 'Tally',
  job: (
    'Hours and budgets',
    'الساعات والميزانيات',
    '工时和预算',
    'Horas y presupuestos',
  ),
  about: (
    'Adds up the hours, finds gaps and writes the weekly report.',
    'يجمع الساعات ويكتشف النواقص ويكتب التقرير الأسبوعي.',
    '汇总工时、找出遗漏，还写周报。',
    'Suma las horas, encuentra huecos y escribe el informe semanal.',
  ),
  good: [
    (
      Wish.week,
      ('Add up your week', 'جمع ساعات أسبوعك', '汇总你这一周', 'Sumar tu semana'),
    ),
    (
      Wish.hours,
      ('Watch a budget', 'متابعة ميزانية', '关注一份预算', 'Vigilar un presupuesto'),
    ),
    (
      Wish.missing,
      (
        'Find missing hours',
        'البحث عن ساعات ناقصة',
        '找出漏记的工时',
        'Encontrar horas que faltan',
      ),
    ),
  ],
);
const pin = Agent(
  id: 'pin',
  name: 'Pin',
  job: (
    'Plans and reminders',
    'الخطط والتذكيرات',
    '计划和提醒',
    'Planes y recordatorios',
  ),
  about: (
    'Plans the week, reminds people and sends files when you agree.',
    'يخطط للأسبوع ويذكّر الفريق ويرسل الملفات بعد موافقتك.',
    '安排一周、提醒大家，你同意后还会发送文件。',
    'Planifica la semana, avisa al equipo y envía archivos si estás de acuerdo.',
  ),
  good: [
    (
      Wish.plan,
      ('Plan a week', 'التخطيط لأسبوع', '安排一周', 'Planificar una semana'),
    ),
    (
      Wish.draft,
      (
        'Draft a project’s tasks',
        'اقتراح مهام لمشروع',
        '草拟项目的任务',
        'Preparar las tareas de un proyecto',
      ),
    ),
    (
      Wish.remind,
      ('Remind somebody', 'تذكير شخص', '提醒某个人', 'Recordar algo a alguien'),
    ),
  ],
);

/// The studio's agents.
const agents = [quill, tally, pin];

DateTime _at(int daysAgo, int hour, int minute) =>
    atMinute(addDays(studyToday, -daysAgo), hour * 60 + minute);

const _checkedNames = <TeamText>[
  ('Read 36 captions', 'قراءة ٣٦ شرحًا', '读了 36 条说明文字', '36 leyendas leídas'),
  (
    'Compared the names with the county list',
    'مقارنة الأسماء بقائمة المقاطعة',
    '和郡里的名录作了对照',
    'Nombres comparados con la lista del condado',
  ),
  (
    'Changed 3 names in the captions',
    'تغيير ٣ أسماء في الشروح',
    '改了说明文字里的 3 个名称',
    '3 nombres cambiados en las leyendas',
  ),
];
const _wroteReport = <TeamText>[
  ('Added up the week', 'جمع ساعات الأسبوع', '汇总了这一周', 'Semana sumada'),
  (
    'Compared it with the week before',
    'مقارنتها بالأسبوع السابق',
    '和前一周作了比较',
    'Comparada con la anterior',
  ),
  (
    'Sent the report to the team',
    'إرسال التقرير إلى الفريق',
    '把周报发给了团队',
    'Informe enviado al equipo',
  ),
];
const _translatedSign = <TeamText>[
  ('Read the sign', 'قراءة اللافتة', '读了标识', 'Señal leída'),
  ('Translated it', 'ترجمتها', '翻译好了', 'Traducida'),
  ('Measured the line', 'قياس طول السطر', '量了行宽', 'Línea medida'),
];

List<Talk> _seedRooms() => [
  Talk(
    'guide',
    project: 'guide',
    members: ['leo', 'sam', 'noor', 'inez', 'quill', 'tally', 'pin'],
    unread: 2,
    messages: [
      Message('leo', _at(0, 9, 12), const (
        'The captions are in. @Quill, please check the plant names against '
            'the county list.',
        'الشروح جاهزة. @Quill، راجع أسماء النباتات على قائمة المقاطعة من فضلك.',
        '说明文字都放进去了。@Quill 请对照郡里的名录检查一下植物名称。',
        'Ya están las leyendas. @Quill, comprueba los nombres de las plantas '
            'con la lista del condado, por favor.',
      )),
      Message(
        'quill',
        _at(0, 9, 14),
        const (
          'Three names were out of date. I put the current ones in.',
          'كانت ثلاثة أسماء قديمة، فوضعت الأسماء الحالية مكانها.',
          '有三个名称已经过时，我换成了现在的名称。',
          'Tres nombres estaban anticuados. He puesto los actuales.',
        ),
        work: AgentWork.over(_checkedNames, seconds: 48),
        card: CardKind.names,
      ),
      Message('noor', _at(0, 9, 31), const (
        'Plates 7 to 9 are scanned. Which one for the cover?',
        'اللوحات من ٧ إلى ٩ ممسوحة ضوئيًا. أيّها للغلاف؟',
        '图版 7 到 9 扫描好了。封面用哪一张？',
        'Las láminas 7 a 9 están escaneadas. ¿Cuál va en la cubierta?',
      ), card: CardKind.plates),
      Message('sam', _at(0, 9, 40), const (
        'The footbridge. The path leads right to it.',
        'جسر المشاة. المسار يقود إليه مباشرة.',
        '人行桥那张。小路正好通到那里。',
        'La pasarela. El sendero lleva justo hasta ella.',
      )),
      Message('inez', _at(0, 9, 52), const (
        'The printer needs the files for the proof by 4 today.',
        'تحتاج المطبعة إلى ملفات النموذج قبل الرابعة اليوم.',
        '印刷厂今天 4 点前要拿到打样的文件。',
        'La imprenta necesita los archivos de la prueba hoy antes de las 4.',
      )),
      Message('pin', _at(0, 9, 53), const (
        'The 24 pages and the map are ready for Millrace Press. The Trust '
            'hasn’t approved plate 9 yet. Shall I send them now, or ask the '
            'Trust first?',
        'الصفحات الأربع والعشرون والخريطة جاهزة لمطبعة ميلريس. لم يعتمد '
            'الصندوق اللوحة ٩ بعد. هل أرسلها الآن أم أسأل الصندوق أولًا؟',
        '24 页和地图可以发给米尔雷斯印刷厂了。基金会还没批准图版 9。'
            '现在就发，还是先问基金会？',
        'Las 24 páginas y el mapa están listos para Imprenta Millrace. La '
            'Fundación aún no ha aprobado la lámina 9. ¿Los envío ya o '
            'pregunto antes a la Fundación?',
      ), card: CardKind.print),
    ],
  ),
  Talk(
    'studio',
    project: 'studio',
    members: ['inez', 'sam', 'tally', 'pin'],
    messages: [
      Message('inez', _at(1, 16, 20), const (
        'Forty people have said yes. Do we need a second table?',
        'أكّد أربعون شخصًا حضورهم. هل نحتاج إلى طاولة ثانية؟',
        '有四十个人说会来。要不要再加一张桌子？',
        'Cuarenta personas han dicho que sí. ¿Necesitamos otra mesa?',
      )),
      Message('maya', _at(1, 16, 32), const (
        'Yes, by the entrance. @Pin, add it to Monday, please.',
        'نعم، عند المدخل. @Pin، أضفها إلى يوم الاثنين من فضلك.',
        '要，放在入口旁边。@Pin 请加到周一。',
        'Sí, junto a la entrada. @Pin, añádela al lunes, por favor.',
      )),
      Message('pin', _at(1, 16, 32), const (
        '“Set up a second table” is on Monday’s list, with Inez.',
        'أصبحت «تجهيز طاولة ثانية» في قائمة الاثنين، مع إينيز.',
        '“再摆一张桌子”已经排到周一，由伊内兹负责。',
        '«Montar una segunda mesa» está en la lista del lunes, con Inez.',
      )),
      Message('sam', _at(0, 8, 55), const (
        'Proof 3 of the map is in the files. The step-free route is on '
            'page 2.',
        'النموذج الثالث للخريطة في الملفات. المسار الخالي من الدرج في الصفحة '
            'الثانية.',
        '地图第 3 版校样已经放进文件里了。无台阶路线在第 2 页。',
        'La prueba 3 del mapa está en los archivos. La ruta sin escalones '
            'está en la página 2.',
      )),
    ],
  ),
  Talk(
    'workshops',
    project: 'workshops',
    members: ['noor', 'inez', 'leo', 'sam', 'quill', 'tally', 'pin'],
    unread: 1,
    messages: [
      Message('noor', _at(2, 11, 5), const (
        'The brief is too long for the leaflet. Can we get it down to half?',
        'النبذة أطول مما تتسع له المطوية. هل يمكن اختصارها إلى النصف؟',
        '简介放在折页上太长了。能不能减到一半？',
        'La descripción es demasiado larga para el folleto. ¿Podemos dejarla '
            'en la mitad?',
      )),
      Message('leo', _at(2, 11, 15), const (
        'It says a few things twice. That’s a good place to start.',
        'فيها أشياء مكررة. من هنا يمكن أن نبدأ.',
        '有几处说了两遍，可以从那里开始。',
        'Dice algunas cosas dos veces. Es un buen punto de partida.',
      )),
      Message('inez', _at(0, 9, 20), const (
        'The first evening is full. Twelve people are on the waiting list.',
        'اكتملت الأمسية الأولى، وفي قائمة الانتظار اثنا عشر شخصًا.',
        '第一晚已经满了，还有十二个人在候补。',
        'La primera tarde está completa. Hay doce personas en lista de espera.',
      )),
    ],
  ),
];

List<Talk> _seedChats() => [
  Talk(
    'tally',
    members: ['tally'],
    unread: 1,
    messages: [
      Message('tally', _at(7, 16, 0), const (
        'The weekly report is with the team.',
        'وصل التقرير الأسبوعي إلى الفريق.',
        '周报已经发给团队了。',
        'El equipo ya tiene el informe semanal.',
      ), work: AgentWork.over(_wroteReport, seconds: 240)),
      Message('tally', _at(0, 9, 5), const (
        'Two entries from Tuesday have no project. My guess is below. Is it '
            'right?',
        'تسجيلان من يوم الثلاثاء بلا مشروع. تخميني أدناه، فهل هو صحيح؟',
        '周二有两条记录没有项目。下面是我的猜测，对吗？',
        'Dos registros del martes no tienen proyecto. Abajo está lo que '
            'creo. ¿Es correcto?',
      ), card: CardKind.entries),
    ],
  ),
  Talk(
    'noor',
    members: ['noor'],
    messages: [
      Message('noor', _at(0, 8, 52), const (
        'Can I borrow the light table this afternoon?',
        'هل يمكنني استعارة طاولة الإضاءة بعد الظهر؟',
        '下午能借用一下灯箱吗？',
        '¿Puedo usar la mesa de luz esta tarde?',
      )),
      Message('maya', _at(0, 8, 54), const (
        'Of course. It’s free from 2.',
        'بالطبع. هي متاحة من الساعة الثانية.',
        '当然。2 点以后都空着。',
        'Claro. Está libre desde las 2.',
      )),
    ],
  ),
  Talk(
    'pin',
    members: ['pin'],
    messages: [
      Message('pin', _at(1, 17, 45), const (
        'Three tasks are due tomorrow. “Proof the studio map” comes first: '
            'Sam needs it back by noon.',
        'موعد ثلاث مهام غدًا. الأولى «مراجعة خريطة الاستوديو»: يحتاج سام إليها '
            'قبل الظهر.',
        '明天有三个任务到期。先做“校对工作室地图”，萨姆中午前要拿回去。',
        'Mañana vencen tres tareas. Primero, «Corregir el mapa del estudio»: '
            'Sam lo necesita antes del mediodía.',
      )),
    ],
  ),
  Talk(
    'chat-1',
    members: ['sam', 'inez'],
    messages: [
      Message('inez', _at(1, 16, 40), const (
        'Who brings the trestles for the second table?',
        'من يحضر حوامل الطاولة الثانية؟',
        '第二张桌子的支架谁来带？',
        '¿Quién trae los caballetes para la segunda mesa?',
      )),
      Message('sam', _at(1, 16, 44), const (
        'I will, on Monday morning.',
        'أنا، صباح الاثنين.',
        '我来，周一早上带过去。',
        'Yo, el lunes por la mañana.',
      )),
    ],
  ),
  Talk(
    'quill',
    members: ['quill'],
    messages: [
      Message('maya', _at(2, 10, 2), const (
        'What is “Footbridge, 200 metres” in Spanish? It’s for the sign.',
        'كيف نكتب «جسر المشاة، ٢٠٠ متر» بالإسبانية؟ النص للّافتة.',
        '“人行桥，200 米”用西班牙语怎么说？标识上要用。',
        '¿Cómo se dice «Footbridge, 200 metres» en español? Es para la señal.',
      )),
      Message('quill', _at(2, 10, 2), const (
        '“Pasarela, 200 m”. It fits on one line.',
        'نكتب «Pasarela, 200 m»، ويتسع لها سطر واحد.',
        '“Pasarela, 200 m”。一行放得下。',
        '«Pasarela, 200 m». Cabe en una línea.',
      ), work: AgentWork.over(_translatedSign, seconds: 6)),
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

const TeamText _keepNames = (
  'Keep three new names?',
  'اعتماد ثلاثة أسماء جديدة؟',
  '保留三个新名称？',
  '¿Conservar tres nombres nuevos?',
);
const TeamText _sendItNow = (
  'Send it now?',
  'إرساله الآن؟',
  '现在就发？',
  '¿Enviarla ya?',
);
const TeamText _waitingForTrust = (
  'Waiting for the Trust',
  'بانتظار الصندوق',
  '在等基金会答复',
  'A la espera de la Fundación',
);
const TeamText _approvedSendIt = (
  'Plate 9 is approved. Send it?',
  'اعتُمدت اللوحة ٩. هل أرسله؟',
  '图版 9 已批准，发吗？',
  'La lámina 9 está aprobada. ¿La envío?',
);

/// What an agent is at with a task it was given, one after the other.
const _taskSteps = <TeamText>[
  ('Reading the task', 'قراءة المهمة', '正在读任务', 'Leyendo la tarea'),
  ('Writing the message', 'كتابة الرسالة', '正在写消息', 'Escribiendo el mensaje'),
  ('Checking it', 'مراجعتها', '正在检查', 'Revisándolo'),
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
      'ST-141': inEveryLanguage((w) => w.pictureOf(24, 36)),
      'ST-142': _keepNames,
      'ST-143': _sendItNow,
      'ST-144': const (
        'Reading the entries',
        'قراءة التسجيلات',
        '正在读记录',
        'Leyendo los registros',
      ),
    });
    _cards.addAll({'ST-142': CardKind.names, 'ST-143': CardKind.print});
  }
}

const _outcomes = <String, Outcome>{
  'ST-106': (
    ask: (
      'Send it to twelve people?',
      'إرسالها إلى اثني عشر شخصًا؟',
      '发给这十二个人？',
      '¿Enviarla a doce personas?',
    ),
    words: (
      'The message to the twelve people is written. It lists 14 materials.',
      'الرسالة إلى الأشخاص الاثني عشر جاهزة، وفيها ١٤ مادة.',
      '给十二个人的消息写好了，里面列了 14 种材料。',
      'El mensaje para las doce personas está escrito. Incluye 14 materiales.',
    ),
    button: ('Send it', 'إرسال', '发送', 'Enviarla'),
    done: (
      'Sent to twelve people',
      'أُرسلت إلى اثني عشر شخصًا',
      '已发给十二个人',
      'Enviada a doce personas',
    ),
  ),
  'ST-107': (
    ask: (
      'Hang them in this order?',
      'تعليقها بهذا الترتيب؟',
      '按这个顺序挂？',
      '¿Colgarlas en este orden?',
    ),
    words: (
      'Here is an order for the twelve signs: the gate first, the studio '
          'door last.',
      'هذا ترتيب للافتات الاثنتي عشرة: البوابة أولًا وباب الاستوديو أخيرًا.',
      '十二块标识的顺序排好了：先挂大门，最后挂工作室门口。',
      'Este es un orden para las doce señales: primero la verja y al final la '
          'puerta del estudio.',
    ),
    button: (
      'Keep the order',
      'اعتماد الترتيب',
      '就按这个顺序',
      'Conservar el orden',
    ),
    done: (
      'The order is in the files',
      'الترتيب في الملفات',
      '顺序已放进文件',
      'El orden está en los archivos',
    ),
  ),
  'ST-109': (
    ask: (
      'Book the big room?',
      'حجز القاعة الكبيرة؟',
      '订大房间？',
      '¿Reservar la sala grande?',
    ),
    words: (
      'The big room is free on Thursday from 17:00 to 20:00.',
      'القاعة الكبيرة متاحة يوم الخميس من ١٧:٠٠ إلى ٢٠:٠٠.',
      '大房间周四 17:00 到 20:00 有空。',
      'La sala grande está libre el jueves de 17:00 a 20:00.',
    ),
    button: ('Book it', 'حجز القاعة', '预订', 'Reservarla'),
    done: (
      'The big room is booked',
      'حُجزت القاعة الكبيرة',
      '大房间已订好',
      'La sala grande está reservada',
    ),
  ),
  'ST-110': (
    ask: (
      'Nine things to pack?',
      'تسعة أشياء للتجهيز؟',
      '带这九样东西？',
      '¿Preparar estas nueve cosas?',
    ),
    words: (
      'Here is a list of nine things to pack for the table.',
      'هذه قائمة بتسعة أشياء تلزم للطاولة.',
      '迎宾台要带的九样东西都列好了。',
      'Esta es una lista de nueve cosas para la mesa.',
    ),
    button: ('Keep the list', 'اعتماد القائمة', '保留清单', 'Conservar la lista'),
    done: (
      'The list is in the files',
      'القائمة في الملفات',
      '清单已放进文件',
      'La lista está en los archivos',
    ),
  ),
};

/// Names Quill changed: the plant, the old name and the current one.
const plantNames = <(TeamText, String, String)>[
  (
    ('Lesser celandine', 'الماميران الصغير', '榕叶毛茛', 'Celidonia menor'),
    'Ranunculus ficaria',
    'Ficaria verna',
  ),
  (
    ('Rosebay willowherb', 'عشبة النار', '柳兰', 'Adelfilla'),
    'Epilobium angustifolium',
    'Chamaenerion angustifolium',
  ),
  (
    ('Amphibious bistort', 'البطباط البرمائي', '两栖蓼', 'Persicaria anfibia'),
    'Polygonum amphibium',
    'Persicaria amphibia',
  ),
];

/// Tuesday's two entries without a project.
final looseEntries = <({DateTime date, int start, int end, TeamText note})>[
  (
    date: addDays(studyToday, -3),
    start: 14 * 60 + 30,
    end: 15 * 60 + 15,
    note: (
      'Call with the Trust',
      'مكالمة مع الصندوق',
      '和基金会通话',
      'Llamada con la Fundación',
    ),
  ),
  (
    date: addDays(studyToday, -3),
    start: 16 * 60 + 10,
    end: 16 * 60 + 30,
    note: (
      'Poster corrections',
      'تصحيحات الملصق',
      '修改海报',
      'Correcciones del cartel',
    ),
  ),
];

/// A stretch of a text before and after a change.
enum Cut { same, gone, fresh }

/// The guide's introduction, with what Quill takes out and puts in: each
/// language is shortened in its own way.
List<(Cut, String)> introductionIn(
  StintLanguage language,
) => switch (language) {
  StintLanguage.en => const [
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
  ],
  StintLanguage.ar => const [
    (
      Cut.same,
      'يتبع هذا الدليل نهر ويند مسافة أربعة أميال، من الطاحونة القديمة في '
          'نورثغيت إلى السدّ في لوور فين. ',
    ),
    (
      Cut.gone,
      'كُتب لمن يودّون معرفة أسماء النباتات التي يمرّون بها في الطريق، '
          'وكذلك لمن يستمتعون ببساطة بنزهة هادئة بجانب الماء. ',
    ),
    (
      Cut.fresh,
      'وهو لمن يريد معرفة النباتات التي يمرّ بها، ولمن يحب نزهة هادئة فحسب. ',
    ),
    (Cut.same, 'لكل محطة '),
    (Cut.gone, 'على المسار '),
    (Cut.same, 'رقم'),
    (
      Cut.gone,
      '، ويمكن العثور على الرقم نفسه على الخريطة المطوية الموجودة في الجيب '
          'الخلفي للكتاب',
    ),
    (Cut.same, '. '),
    (
      Cut.gone,
      'لا تحتاج النزهة إلى أي معدات خاصة، وإن كان ارتداء حذاء مقاوم للماء '
          'فكرة جيدة بعد المطر. ',
    ),
    (
      Cut.fresh,
      'تجده على الخريطة المطوية في آخر الكتاب. وبعد المطر يلزم حذاء مقاوم '
          'للماء.',
    ),
  ],
  StintLanguage.zh => const [
    (Cut.same, '本书沿着文德河走四英里，从诺斯盖特的老磨坊到下芬的水坝。'),
    (Cut.gone, '它是写给那些想知道一路上经过的植物叫什么名字的人的，同时也写给那些只是喜欢在水边安静散步的人。'),
    (Cut.fresh, '写给想认识沿途植物的人，也写给只想安静走走的人。'),
    (Cut.same, '每一站'),
    (Cut.gone, '在路线上'),
    (Cut.same, '都有编号'),
    (Cut.gone, '，而且同样的编号可以在书后口袋里的折页地图上找到'),
    (Cut.same, '。'),
    (Cut.gone, '这段路不需要任何特别的装备，不过下过雨以后，穿一双防水靴会是个好主意。'),
    (Cut.fresh, '书后的折页地图上也有。雨后请穿防水靴。'),
  ],
  StintLanguage.es => const [
    (
      Cut.same,
      'Esta guía sigue el río Wend durante cuatro millas, desde el viejo '
          'molino de Northgate hasta la presa de Lower Fen. ',
    ),
    (
      Cut.gone,
      'Se escribió para las personas a las que les gustaría conocer los '
          'nombres de las plantas que encuentran por el camino, y también '
          'para las que simplemente disfrutan de un paseo tranquilo junto al '
          'agua. ',
    ),
    (
      Cut.fresh,
      'Es para quien quiere conocer las plantas del camino y para quien solo '
          'busca un paseo tranquilo. ',
    ),
    (Cut.same, 'Cada parada '),
    (Cut.gone, 'de la ruta '),
    (Cut.same, 'tiene un número'),
    (
      Cut.gone,
      ', y ese mismo número se puede encontrar en el mapa desplegable que hay '
          'en el bolsillo del final del libro',
    ),
    (Cut.same, '. '),
    (
      Cut.gone,
      'No hace falta ningún equipo especial para el paseo, aunque un par de '
          'botas impermeables es una buena idea después de la lluvia. ',
    ),
    (
      Cut.fresh,
      'Está también en el mapa desplegable del final. Si ha llovido, lleva '
          'botas impermeables.',
    ),
  ],
};

/// The introduction as it was, or with [other]'s stretches in it.
String introductionText(StintLanguage language, {Cut other = Cut.gone}) => [
  for (final (cut, text) in introductionIn(language))
    if (cut == Cut.same || cut == other) text,
].join();

/// How long the introduction was, and is now.
({int before, int after}) introductionLength(StintWords w) => (
  before: w.lengthOf(introductionText(w.language)),
  after: w.lengthOf(introductionText(w.language, other: Cut.fresh)),
);

Map<String, List<(TeamText, Rule)>> _seedRules() => {
  'quill': [
    (
      (
        'Read a project’s texts',
        'قراءة نصوص مشروع',
        '阅读项目的文字',
        'Leer los textos de un proyecto',
      ),
      Rule.always,
    ),
    (('Change a text', 'تعديل نص', '修改文字', 'Cambiar un texto'), Rule.ask),
    (
      ('Write to a client', 'مراسلة عميل', '给客户写信', 'Escribir a un cliente'),
      Rule.never,
    ),
  ],
  'tally': [
    (
      (
        'Read everyone’s hours',
        'قراءة ساعات الجميع',
        '查看所有人的工时',
        'Leer las horas de todos',
      ),
      Rule.always,
    ),
    (
      (
        'Give an entry a project',
        'تحديد مشروع لتسجيل',
        '给记录指定项目',
        'Asignar un proyecto a un registro',
      ),
      Rule.ask,
    ),
    (
      (
        'Send the weekly report to the team',
        'إرسال التقرير الأسبوعي إلى الفريق',
        '把周报发给团队',
        'Enviar el informe semanal al equipo',
      ),
      Rule.always,
    ),
    (
      ('Change a budget', 'تعديل ميزانية', '修改预算', 'Cambiar un presupuesto'),
      Rule.never,
    ),
  ],
  'pin': [
    (
      (
        'Add tasks to the plan',
        'إضافة مهام إلى الخطة',
        '往计划里加任务',
        'Añadir tareas al plan',
      ),
      Rule.ask,
    ),
    (
      ('Remind teammates', 'تذكير الزملاء', '提醒同事', 'Avisar al equipo'),
      Rule.ask,
    ),
    (
      (
        'Send files to a printer',
        'إرسال ملفات إلى مطبعة',
        '把文件发给印刷厂',
        'Enviar archivos a una imprenta',
      ),
      Rule.ask,
    ),
    (('Pay for anything', 'دفع أي مبلغ', '付款', 'Pagar algo'), Rule.never),
  ],
};

Map<String, List<Routine>> _seedRoutines() => {
  'quill': [
    (
      name: (
        'Check new captions',
        'مراجعة الشروح الجديدة',
        '检查新的说明文字',
        'Revisar las leyendas nuevas',
      ),
      when: (
        'When one is added',
        'عند إضافة شرح',
        '每次添加时',
        'Cuando se añade una',
      ),
      on: true,
    ),
    (
      name: (
        'Translate the signs',
        'ترجمة اللافتات',
        '翻译标识',
        'Traducir las señales',
      ),
      when: (
        'When a text is final',
        'عند اعتماد النص',
        '文字定稿后',
        'Cuando un texto es definitivo',
      ),
      on: false,
    ),
  ],
  'tally': [
    (
      name: ('Weekly report', 'التقرير الأسبوعي', '周报', 'Informe semanal'),
      when: (
        'Fridays at 16:00',
        'كل جمعة الساعة ١٦:٠٠',
        '每周五 16:00',
        'Los viernes a las 16:00',
      ),
      on: true,
    ),
    (
      name: ('Missing hours', 'الساعات الناقصة', '漏记的工时', 'Horas que faltan'),
      when: (
        'Every day at 18:00',
        'كل يوم الساعة ١٨:٠٠',
        '每天 18:00',
        'Todos los días a las 18:00',
      ),
      on: true,
    ),
  ],
  'pin': [
    (
      name: ('Plan the week', 'خطة الأسبوع', '安排一周', 'Planificar la semana'),
      when: (
        'Mondays at 8:30',
        'كل اثنين الساعة ٨:٣٠',
        '每周一 8:30',
        'Los lunes a las 8:30',
      ),
      on: true,
    ),
    (
      name: (
        'Remind of deadlines',
        'التذكير بالمواعيد',
        '提醒截止日期',
        'Avisar de los plazos',
      ),
      when: ('Two days before', 'قبلها بيومين', '提前两天', 'Dos días antes'),
      on: true,
    ),
  ],
};

const _past = <String, List<PastWork>>{
  'quill': [
    (
      title: (
        'Checked the plant names',
        'مراجعة أسماء النباتات',
        '检查了植物名称',
        'Nombres de plantas revisados',
      ),
      project: 'guide',
      when: ('Today, 48 s', 'اليوم، ٤٨ ث', '今天，48 秒', 'Hoy, 48 s'),
      steps: _checkedNames,
    ),
    (
      title: ('Translated a sign', 'ترجمة لافتة', '翻译了一块标识', 'Señal traducida'),
      project: 'guide',
      when: ('Wednesday, 6 s', 'الأربعاء، ٦ ث', '周三，6 秒', 'Miércoles, 6 s'),
      steps: _translatedSign,
    ),
    (
      title: (
        'Checked the leaflet',
        'مراجعة المطوية',
        '检查了折页',
        'Folleto revisado',
      ),
      project: 'workshops',
      when: ('Tuesday, 1 min', 'الثلاثاء، ١ د', '周二，1 分钟', 'Martes, 1 min'),
      steps: [
        (
          'Read four pages',
          'قراءة أربع صفحات',
          '读了四页',
          'Cuatro páginas leídas',
        ),
        (
          'Found two typing mistakes',
          'العثور على خطأين مطبعيين',
          '找到两处错字',
          'Dos erratas encontradas',
        ),
        ('Marked both', 'وضع علامة عليهما', '都标出来了', 'Las dos marcadas'),
      ],
    ),
  ],
  'tally': [
    (
      title: (
        'Looked for missing hours',
        'البحث عن ساعات ناقصة',
        '查找了漏记的工时',
        'Horas que faltan buscadas',
      ),
      project: null,
      when: ('Yesterday, 1 min', 'أمس، ١ د', '昨天，1 分钟', 'Ayer, 1 min'),
      steps: [
        (
          'Read the entries of five people',
          'قراءة تسجيلات خمسة أشخاص',
          '看了五个人的记录',
          'Registros de cinco personas leídos',
        ),
        (
          'Found two from Tuesday without a project',
          'العثور على تسجيلين من الثلاثاء بلا مشروع',
          '发现周二有两条没有项目',
          'Dos del martes sin proyecto',
        ),
        (
          'Asked Maya which project they belong to',
          'سؤال مايا عن مشروعهما',
          '问了玛雅它们属于哪个项目',
          'Maya preguntada por el proyecto',
        ),
      ],
    ),
    (
      title: (
        'Wrote the weekly report',
        'كتابة التقرير الأسبوعي',
        '写了周报',
        'Informe semanal escrito',
      ),
      project: null,
      when: ('Nov 13, 4 min', '١٣ نوفمبر، ٤ د', '11月13日，4 分钟', '13 nov, 4 min'),
      steps: _wroteReport,
    ),
  ],
  'pin': [
    (
      title: (
        'Got the files ready for the printer',
        'تجهيز الملفات للمطبعة',
        '为印刷厂备好了文件',
        'Archivos listos para la imprenta',
      ),
      project: 'guide',
      when: ('Today, 2 min', 'اليوم، ٢ د', '今天，2 分钟', 'Hoy, 2 min'),
      steps: [
        (
          'Collected 24 pages and the map',
          'جمع ٢٤ صفحة والخريطة',
          '收齐了 24 页和地图',
          '24 páginas y el mapa reunidos',
        ),
        (
          'Checked the page sizes',
          'مراجعة مقاسات الصفحات',
          '检查了页面尺寸',
          'Tamaño de las páginas revisado',
        ),
        (
          'Saw that plate 9 isn’t approved',
          'ملاحظة أن اللوحة ٩ غير معتمدة',
          '发现图版 9 还没批准',
          'La lámina 9 no está aprobada',
        ),
      ],
    ),
    (
      title: (
        'Added a second table',
        'إضافة طاولة ثانية',
        '加了第二张桌子',
        'Segunda mesa añadida',
      ),
      project: 'studio',
      when: ('Thursday, 3 s', 'الخميس، ٣ ث', '周四，3 秒', 'Jueves, 3 s'),
      steps: [
        (
          'Read Maya’s message',
          'قراءة رسالة مايا',
          '读了玛雅的消息',
          'Mensaje de Maya leído',
        ),
        (
          'Added a task for Monday',
          'إضافة مهمة ليوم الاثنين',
          '加了一个周一的任务',
          'Tarea añadida para el lunes',
        ),
      ],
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

const TeamText _texts = ('Texts', 'النصوص', '文字', 'Textos');
const TeamText _map = ('Map', 'الخريطة', '地图', 'Mapa');
const TeamText _plates = ('Plates', 'اللوحات', '图版', 'Láminas');
const TeamText _guests = ('Guests', 'الضيوف', '访客', 'Invitados');
const TeamText _lists = ('Lists', 'القوائم', '清单', 'Listas');

/// The guide's introduction among its files.
const TeamText introductionFile = (
  'Introduction',
  'المقدمة',
  '引言',
  'Introducción',
);

/// Noor's three pictures for the guide, plates 7 to 9.
const plateNames = <TeamText>[
  ('Plate 7, reeds', 'اللوحة ٧، القصب', '图版 7，芦苇', 'Lámina 7, carrizos'),
  (
    'Plate 8, footbridge',
    'اللوحة ٨، جسر المشاة',
    '图版 8，人行桥',
    'Lámina 8, pasarela',
  ),
  ('Plate 9, heron', 'اللوحة ٩، مالك الحزين', '图版 9，苍鹭', 'Lámina 9, garza'),
];

final _files = <String, List<ProjectFile>>{
  'guide': [
    (
      folder: _texts,
      name: introductionFile,
      kind: FileKind.text,
      who: 'leo',
      at: _at(2, 15, 10),
    ),
    (
      folder: _texts,
      name: ('Captions', 'الشروح', '说明文字', 'Leyendas'),
      kind: FileKind.text,
      who: 'quill',
      at: _at(0, 9, 14),
    ),
    (
      folder: _map,
      name: ('Walking route', 'مسار المشي', '步行路线', 'Ruta a pie'),
      kind: FileKind.map,
      who: 'sam',
      at: _at(1, 17, 5),
    ),
    (
      folder: _map,
      name: (
        'Names on the map',
        'الأسماء على الخريطة',
        '地图上的名称',
        'Nombres en el mapa',
      ),
      kind: FileKind.sheet,
      who: 'sam',
      at: _at(3, 10, 30),
    ),
    for (final (i, name) in plateNames.indexed)
      (
        folder: _plates,
        name: name,
        kind: FileKind.plate,
        who: 'noor',
        at: _at(0, 9, 29 + i),
      ),
  ],
  'studio': [
    (
      folder: _map,
      name: (
        'Studio map, proof 3',
        'خريطة الاستوديو، النموذج ٣',
        '工作室地图，第 3 版校样',
        'Mapa del estudio, prueba 3',
      ),
      kind: FileKind.map,
      who: 'sam',
      at: _at(1, 17, 31),
    ),
    (
      folder: _guests,
      name: ('Guest list', 'قائمة الضيوف', '访客名单', 'Lista de invitados'),
      kind: FileKind.sheet,
      who: 'inez',
      at: _at(2, 14, 0),
    ),
    (
      folder: _guests,
      name: ('Invitation', 'الدعوة', '邀请函', 'Invitación'),
      kind: FileKind.text,
      who: 'maya',
      at: _at(9, 11, 20),
    ),
  ],
  'workshops': [
    (
      folder: _texts,
      name: ('Leaflet', 'المطوية', '折页', 'Folleto'),
      kind: FileKind.text,
      who: 'noor',
      at: _at(3, 16, 45),
    ),
    (
      folder: _lists,
      name: ('Materials', 'المواد', '材料', 'Materiales'),
      kind: FileKind.sheet,
      who: 'noor',
      at: _at(3, 12, 10),
    ),
    (
      folder: _lists,
      name: ('Waiting list', 'قائمة الانتظار', '候补名单', 'Lista de espera'),
      kind: FileKind.sheet,
      who: 'inez',
      at: _at(0, 9, 18),
    ),
  ],
};
