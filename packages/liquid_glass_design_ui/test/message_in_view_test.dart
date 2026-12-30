// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => GlassApp(home: child),
    messageFields: {
      'composer': (words) => GlassComposer(controller: words, onSend: (_) {}),
    },
  );
}
