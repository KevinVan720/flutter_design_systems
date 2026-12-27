/// What the editions with the earlier pages still need: until every edition
/// has the new ones. Then this file goes, and with it Place.assistant,
/// Place.bar, Place.withoutAssistant, TaskLayout, and the controller's
/// taskLayout and showLayout.
library;

import 'controller.dart';
import 'models.dart';
import 'words.dart';

extension WordsBefore on StintWords {
  String _w(String en, String ar, String zh, String es) =>
      (en, ar, zh, es).inLanguage(language);

  String place(Place value) =>
      value == Place.assistant ? assistant : nameOf(value);

  /// [place] where five names share a phone's width in a wide face: Arabic
  /// drops the article, all but today's, which needs it.
  String placeShort(Place value) => arabic
      ? ['اليوم', 'مهام', 'مشاريع', 'وقت', 'مساعد', 'ضبط'][value.index]
      : place(value);
  String layoutName(TaskLayout l) => [list, table][l.index];

  /// The tour's steps over Today, a title and a line each: the timer, the
  /// day's plan, the week and the commands key.
  List<(String, String)> get tour => [
    tourSteps[1],
    tourSteps[2],
    (
      _w('Your week', 'أسبوعك', '你的一周', 'Tu semana'),
      _w(
        'Open tasks and logged hours so far. Press one to see what’s behind it.',
        'المهام المفتوحة والساعات المسجّلة حتى الآن. اضغط على أي منهما لعرض التفاصيل.',
        '这里是目前未完成的任务和已记录的工时。点按任意一项，可查看详情。',
        'Tareas pendientes y horas registradas hasta ahora. Pulsa una de las cifras para ver los detalles.',
      ),
    ),
    (
      tourSteps[3].$1,
      _w(
        'This key lists every place and command. The tour is there too, should you want it again.',
        'يعرض هذا الزر كل الأماكن والأوامر، ومنها هذه الجولة إن أردتها مجددًا.',
        '这个按钮列出所有页面和命令。想再看一遍导览，也可以从这里开始。',
        'Este botón muestra todas las secciones y todos los comandos. El recorrido también está ahí, por si quieres repetirlo.',
      ),
    ),
  ];
}

extension FiltersBefore on TaskFilters {
  /// How many of them narrow the list to less than every task.
  int get count =>
      (status == TaskStatus.all ? 0 : 1) +
      projects.length +
      assignees.length +
      labels.length;
  bool get active => count != 0 || search.trim().isNotEmpty;

  /// Shows every task.
  void reset() {
    clear();
    status = TaskStatus.all;
  }
}

extension ActiveFiltersBefore on StintController {
  /// Each filter that narrows the list to less than every task.
  List<StintActiveFilter> get activeFilters => [
    if (filters.status != TaskStatus.all)
      (
        label: words.statusName(filters.status),
        clear: () => filter((f) => f.status = TaskStatus.all),
      ),
    ...chosenFilters.skip(filters.status == TaskStatus.open ? 0 : 1),
  ];
}
