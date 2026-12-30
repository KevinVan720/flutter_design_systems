// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => MinimalApp(home: child),
    messageFields: {
      for (final variant in MinimalComposerVariant.values)
        'composer, ${variant.name}': (words) => MinimalComposer(
          controller: words,
          variant: variant,
          onSend: (_) {},
        ),
    },
  );
}
