// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => AntApp(home: child),
    messageFields: {
      'sender': (words) =>
          AntSender(controller: words, sendLabel: 'Send', onSubmitted: (_) {}),
    },
  );
}
