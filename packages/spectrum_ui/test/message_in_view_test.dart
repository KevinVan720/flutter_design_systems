// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => SpectrumApp(home: child),
    messageFields: {
      for (final compact in [true, false])
        compact ? 'prompt field, compact' : 'prompt field': (words) =>
            SpectrumPromptField(
              controller: words,
              hintText: 'Message',
              sendLabel: 'Send',
              isCompact: compact,
              onSubmitted: (_) {},
            ),
    },
  );
}
