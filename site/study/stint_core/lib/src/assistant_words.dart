import 'models.dart';
import 'words.dart';

/// What the assistant can take over. Each is one line to pick.
enum AssistantThing { week, monday, brief, reminder }

/// The Assistant page's words, and what it says.
extension AssistantWords on StintWords {
  String _w(String en, String ar, String zh, String es) =>
      (en, ar, zh, es).inLanguage(language);

  /// A person's first name: 'Sam Okafor' is Sam.
  String firstName(String name) =>
      name.split(language == StintLanguage.zh ? '·' : ' ').first;

  /// A weekday's whole name, as a sentence has it.
  String weekdayInFull(DateTime day) => switch (language) {
    StintLanguage.en => const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    StintLanguage.es => const [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ],
    _ => weekdayNames,
  }[day.weekday - 1];

  /// A task's name inside a sentence.
  String quoted(String name) => _w('“$name”', '«$name»', '“$name”', '«$name»');

  /// [text]'s first letter as a sentence begins.
  String _begin(String text) => '${text[0].toUpperCase()}${text.substring(1)}';

  // The page.
  String get assistantGreeting => _w(
    'What can I take off your list?',
    'ما الذي أستطيع إنجازه عنك؟',
    '有什么可以交给我？',
    '¿De qué me encargo?',
  );
  String get assistantHint =>
      _w('Ask for something', 'اطلب شيئًا', '说说要做什么', 'Pide algo');
  String get assistantDemo => _w(
    'A demo: the answers are written in advance',
    'عرض تجريبي: الإجابات مكتوبة مسبقًا',
    '演示：回答都是预先写好的',
    'Demostración: las respuestas están escritas de antemano',
  );
  String get newChat =>
      _w('New chat', 'محادثة جديدة', '新对话', 'Conversación nueva');
  String get stopped => _w('Stopped', 'توقّف', '已停止', 'Detenido');
  String get goOn => _w('Go on', 'متابعة', '继续', 'Seguir');
  String get copy => _w('Copy', 'نسخ', '复制', 'Copiar');
  String get copied => _w('Copied', 'تم النسخ', '已复制', 'Copiado');
  String get speak => _w('Speak', 'تحدّث', '语音输入', 'Hablar');
  String get listening => _w('Listening', 'جارٍ الاستماع', '正在听', 'Escuchando');
  String get voiceMessage =>
      _w('Voice message', 'رسالة صوتية', '语音消息', 'Mensaje de voz');
  String get play => _w('Play', 'تشغيل', '播放', 'Reproducir');
  String get pause => _w('Pause', 'إيقاف مؤقت', '暂停', 'Pausar');
  String get answerStarted =>
      _w('Answer started', 'بدأت الإجابة', '开始回答', 'Respuesta empezada');
  String get answerFinished =>
      _w('Answer finished', 'انتهت الإجابة', '回答完毕', 'Respuesta terminada');
  String get answerNeeded => _w(
    'Your answer is needed',
    'بانتظار إجابتك',
    '需要你来决定',
    'Hace falta tu respuesta',
  );

  /// A card that was put aside, back again.
  String get showAgain =>
      _w('Show again', 'عرض مجددًا', '再看一次', 'Mostrar de nuevo');
  String get notNow => _w('Not now', 'ليس الآن', '暂时不用', 'Ahora no');
  String get openTheTask =>
      _w('Open the task', 'فتح المهمة', '打开任务', 'Abrir la tarea');

  /// What is asked for: [project] is the workshops' name, [person] a
  /// teammate's first name.
  String askFor(
    AssistantThing thing, {
    required String project,
    required String person,
  }) => switch (thing) {
    AssistantThing.week => _w(
      'How did my week go?',
      'كيف كان أسبوعي؟',
      '我这周过得怎么样？',
      '¿Cómo ha ido mi semana?',
    ),
    AssistantThing.monday => _w(
      'Plan Monday for me',
      'ضع لي خطة ليوم الاثنين',
      '帮我安排周一',
      'Planifica mi lunes',
    ),
    AssistantThing.brief => _w(
      'Shorten the brief for $project',
      'اختصر نبذة $project',
      '把“$project”的简介改短',
      'Acorta la descripción de $project',
    ),
    AssistantThing.reminder => _w(
      'Remind $person about the signs',
      'ذكّر $person باللافتات',
      '提醒$person挂标识',
      'Recuérdale a $person lo de las señales',
    ),
  };

  String get onlyTheseFour => _w(
    'I can only do the four things below. This is a demo, and what I say in it was written in advance.',
    'لا أستطيع هنا إلا الأشياء الأربعة أدناه. هذا عرض تجريبي، وما أقوله فيه مكتوب مسبقًا.',
    '我只会下面这四件事。这是演示，我说的都是预先写好的。',
    'Solo puedo hacer las cuatro cosas de abajo. Esto es una demostración y lo que digo está escrito de antemano.',
  );

  // How did my week go?
  String get readingTimesheet => _w(
    'Reading your timesheet',
    'قراءة سجل ساعاتك',
    '正在查看你的工时表',
    'Leyendo tu hoja de horas',
  );
  String lookedAtEntries(int count) => _w(
    count == 1 ? 'Looked at 1 entry' : 'Looked at $count entries',
    'التسجيلات التي روجعت: ${number(count)}',
    '看了 $count 条记录',
    count == 1 ? '1 registro revisado' : '$count registros revisados',
  );
  String dayAndTime(DateTime day, int minutes) =>
      '${_begin(weekdayInFull(day))}$listSeparator${duration(minutes)}';
  String theWeekBefore(int minutes) => _w(
    'The week before, ${duration(minutes)}',
    'الأسبوع السابق، ${duration(minutes)}',
    '前一周、${duration(minutes)}',
    'La semana anterior, ${duration(minutes)}',
  );
  String get noWeekYet => _w(
    'There are no entries in your timesheet this week, so there is nothing to add up yet.',
    'لا توجد تسجيلات في سجل ساعاتك هذا الأسبوع، فلا شيء لجمعه بعد.',
    '你的工时表这周还没有记录，暂时没有可以汇总的。',
    'Tu hoja de horas no tiene registros esta semana, así que aún no hay nada que sumar.',
  );

  /// The week's [total], and how it stands against the week before.
  String weekInWords(int total, int change) {
    final all = duration(total), by = duration(change.abs());
    return change == 0
        ? _w(
            'You worked $all this week, as much as the week before.',
            'عملت هذا الأسبوع $all، مثل الأسبوع السابق.',
            '你这周工作了 $all，和前一周一样。',
            'Esta semana has trabajado $all, lo mismo que la anterior.',
          )
        : change > 0
        ? _w(
            'You worked $all this week, $by more than the week before.',
            'عملت هذا الأسبوع $all، أي أكثر من الأسبوع السابق بمقدار $by.',
            '你这周工作了 $all，比前一周多 $by。',
            'Esta semana has trabajado $all, $by más que la anterior.',
          )
        : _w(
            'You worked $all this week, $by less than the week before.',
            'عملت هذا الأسبوع $all، أي أقل من الأسبوع السابق بمقدار $by.',
            '你这周工作了 $all，比前一周少 $by。',
            'Esta semana has trabajado $all, $by menos que la anterior.',
          );
  }

  String weekMostly(
    String project,
    int minutes,
    DateTime day,
    int longest,
  ) => _w(
    'The largest part went to $project, ${duration(minutes)}. Your longest day was ${weekdayInFull(day)}, with ${duration(longest)}.',
    'ذهب الجزء الأكبر إلى $project، ${duration(minutes)}. وكان أطول يوم ${weekdayInFull(day)}، ${duration(longest)}.',
    '花时间最多的是“$project”，${duration(minutes)}。最长的一天是${weekdayInFull(day)}，${duration(longest)}。',
    'La mayor parte fue para $project, ${duration(minutes)}. El día más largo fue el ${weekdayInFull(day)}, con ${duration(longest)}.',
  );
  String timerNotCounted(String task) => _w(
    'The timer on ${quoted(task)} is still running. Its time is not in here yet.',
    'ما زال المؤقّت يعمل على ${quoted(task)}، ووقته غير محسوب هنا بعد.',
    '${quoted(task)}还在计时，这段时间没有算进来。',
    'El cronómetro de ${quoted(task)} sigue en marcha. Ese tiempo aún no está contado aquí.',
  );
  String thanBefore(int change) => change < 0
      ? _w(
          'Less than last week',
          'أقل من السابق',
          '比上周少',
          'Menos que la anterior',
        )
      : _w(
          'More than last week',
          'أكثر من السابق',
          '比上周多',
          'Más que la anterior',
        );
  String get openTheReport =>
      _w('Open the report', 'فتح التقرير', '打开报表', 'Abrir el informe');

  // Plan Monday for me.
  String get lookingAtTasks => _w(
    'Looking at your open tasks',
    'النظر في مهامك المفتوحة',
    '正在看你的未完成任务',
    'Mirando tus tareas abiertas',
  );
  String lookedAtTasks(int count) => _w(
    count == 1 ? 'Looked at 1 open task' : 'Looked at $count open tasks',
    'المهام المفتوحة التي روجعت: ${number(count)}',
    '看了 $count 个未完成任务',
    count == 1
        ? '1 tarea abierta revisada'
        : '$count tareas abiertas revisadas',
  );
  String taskDue(String title, DateTime due) =>
      '$title$listSeparator${shortDate(due)}';
  String mondayInWords(DateTime day) => _w(
    'This is Monday, ${shortDate(day)}, with lunch left free. Once you add it, each task is due that day and reminds you when its block starts.',
    'هذا يوم الاثنين، ${shortDate(day)}، مع ترك وقت الغداء حرًّا. عند إضافته يصبح موعد كل مهمة ذلك اليوم، ويصلك تذكير حين تبدأ فترتها.',
    '这是周一（${shortDate(day)}）的安排，午休空了出来。加入以后，每个任务都在当天到期，并在时段开始时提醒你。',
    'Así queda el lunes, ${shortDate(day)}, con la comida libre. Al añadirlo, cada tarea vence ese día y te avisa cuando empieza su bloque.',
  );
  String get nothingForMonday => _w(
    'None of your open tasks is left to plan, so Monday stays as it is.',
    'لا توجد مهام مفتوحة لك تحتاج إلى تخطيط، فيبقى يوم الاثنين كما هو.',
    '你没有还需要安排的未完成任务，周一保持原样。',
    'No te queda ninguna tarea abierta por planificar, así que el lunes sigue como está.',
  );
  String fromTo(int start, int end) => '${clock(start)}–${clock(end)}';
  String get addToMonday =>
      _w('Add to Monday', 'إضافة إلى يوم الاثنين', '加入周一', 'Añadir al lunes');
  String takeOut(String title) => _w(
    'Remove ${quoted(title)}',
    'إزالة ${quoted(title)}',
    '移除${quoted(title)}',
    'Quitar ${quoted(title)}',
  );
  String blocksAdded(int count) => _w(
    count == 1 ? '1 block added to Monday' : '$count blocks added to Monday',
    'الفترات المضافة إلى يوم الاثنين: ${number(count)}',
    '已把 $count 个时段加入周一',
    count == 1
        ? '1 bloque añadido al lunes'
        : '$count bloques añadidos al lunes',
  );
  String get mondayLeft => _w(
    'Monday stays as it is',
    'يبقى يوم الاثنين كما هو',
    '周一保持原样',
    'El lunes sigue como está',
  );

  // Shorten the brief.
  String get readingBrief => _w(
    'Reading the brief',
    'قراءة النبذة',
    '正在读简介',
    'Leyendo la descripción',
  );

  /// How long a text is: in words, or in Chinese in characters.
  int lengthOf(String text) => language == StintLanguage.zh
      ? text.runes.where((r) => r >= 0x4e00 && r <= 0x9fff).length
      : text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  String readWords(int count) => _w(
    'Read $count words',
    'الكلمات التي قُرئت: ${number(count)}',
    '读了 $count 个字',
    '$count palabras leídas',
  );
  String saidTwice(int lines) => _w(
    lines == 1
        ? '1 sentence says its point twice'
        : '$lines sentences say their point twice',
    'الجمل التي تكرر معناها: ${number(lines)}',
    '$lines 句话把意思说了两遍',
    lines == 1 ? '1 frase se repite' : '$lines frases se repiten',
  );
  String shorterInWords(int before, int after) => _w(
    'It says the same in $after words instead of $before.',
    'المعنى نفسه، وعدد الكلمات ${number(after)} بدلًا من ${number(before)}.',
    '意思不变，从 $before 个字减到 $after 个字。',
    'Dice lo mismo en $after palabras en lugar de $before.',
  );
  String alreadyShort(int count) => _w(
    'The brief is down to $count words already. I would leave it there.',
    'النبذة مختصرة بالفعل، وعدد كلماتها ${number(count)}. الأفضل تركها كما هي.',
    '简介已经只有 $count 个字了，我觉得不用再改。',
    'La descripción ya se queda en $count palabras. Yo la dejaría así.',
  );
  String get noBrief => _w(
    'There is no project here to shorten a brief for.',
    'لا يوجد هنا مشروع لاختصار نبذته.',
    '这里没有可以改简介的项目。',
    'Aquí no hay ningún proyecto cuya descripción acortar.',
  );
  String briefOfProject(String project) => _w(
    '$project, brief',
    'نبذة $project',
    '$project的简介',
    '$project, descripción',
  );
  String get keep => _w('Keep', 'اعتماد', '保留改动', 'Conservar');
  String briefKept(int count) => _w(
    'The brief is $count words now',
    'أصبح عدد كلمات النبذة ${number(count)}',
    '简介现在是 $count 个字',
    'La descripción tiene ahora $count palabras',
  );
  String get briefLeft => _w(
    'The brief stays as it was',
    'تبقى النبذة كما كانت',
    '简介保持原样',
    'La descripción se queda como estaba',
  );

  // Remind Sam about the signs.
  String writingTo(String person) => _w(
    'Writing to $person',
    'مراسلة $person',
    '正在给$person发邮件',
    'Escribiendo a $person',
  );
  String emailTo(String person) => _w(
    'Email to $person',
    'رسالة بريد إلى $person',
    '发给$person的邮件',
    'Correo a $person',
  );
  String get emailNotConnected => _w(
    'Email isn’t connected',
    'البريد غير متصل',
    '邮箱没有连接',
    'El correo no está conectado',
  );
  String nothingSent(String task, DateTime due) => _w(
    'Nothing has been sent. ${quoted(task)} is due on ${weekdayInFull(due)}, ${shortDate(due)}.',
    'لم يُرسل شيء. موعد ${quoted(task)} هو ${weekdayInFull(due)}، ${shortDate(due)}.',
    '什么都没有发出去。${quoted(task)}${weekdayInFull(due)}（${shortDate(due)}）到期。',
    'No se ha enviado nada. ${quoted(task)} vence el ${weekdayInFull(due)}, ${shortDate(due)}.',
  );
  String howToRemind(String person) => _w(
    'How should I remind $person?',
    'كيف أذكّر $person؟',
    '怎么提醒$person？',
    '¿Cómo se lo recuerdo a $person?',
  );
  String get byComment => _w(
    'Comment on the task',
    'تعليق على المهمة',
    '在任务里评论',
    'Comentar en la tarea',
  );
  String get byReminder => _w(
    'Turn on its reminder',
    'تفعيل تذكير المهمة',
    '打开任务提醒',
    'Activar su recordatorio',
  );
  String signsComment(String person, DateTime due) => _w(
    '$person, the signs are due on ${weekdayInFull(due)}. Can you hang them by then?',
    '$person، موعد اللافتات ${weekdayInFull(due)}. هل يمكن تعليقها قبل ذلك؟',
    '$person，标识${weekdayInFull(due)}到期，能在那之前挂好吗？',
    '$person, las señales vencen el ${weekdayInFull(due)}. ¿Puedes colgarlas antes?',
  );
  String commentStands(String task) => _w(
    'Your comment is on ${quoted(task)}',
    'أُضيف تعليقك إلى ${quoted(task)}',
    '你的评论已经写在${quoted(task)}里',
    'Tu comentario está en ${quoted(task)}',
  );
  String reminderStands(String person, DateTime due, int minute) => _w(
    'The task reminds $person on ${weekdayInFull(due)} at ${clock(minute)}',
    'ستذكّر المهمة $person يوم ${weekdayInFull(due)} الساعة ${clock(minute)}',
    '任务会在${weekdayInFull(due)} ${clock(minute)} 提醒$person',
    'La tarea avisa a $person el ${weekdayInFull(due)} a las ${clock(minute)}',
  );
  String get notReminded => _w(
    'Nothing was sent',
    'لم يُرسل شيء',
    '没有发送任何提醒',
    'No se ha enviado nada',
  );
  String noOpenSigns(String person) => _w(
    'The signs are not on $person’s list any more, so there is nothing to remind them of.',
    'لم تعد اللافتات في قائمة $person، فلا حاجة إلى تذكير.',
    '标识已经不在$person的任务里，不用提醒了。',
    'Las señales ya no están en la lista de $person, así que no hay nada que recordar.',
  );
}
