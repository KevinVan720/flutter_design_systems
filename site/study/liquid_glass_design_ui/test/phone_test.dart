import '../../stint_core/test/support/phone.dart';
import 'support/stint.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  // Not a project's talk: it opens at its end, its words under the glass of the bar, as in Messages.
  pages: const ['today', 'tasks', 'detail', 'comments', 'projects', 'time', 'report', 'assistant', 'settings'],
  app: stint,
  loadFonts: loadFaces,
);
