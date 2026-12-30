// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => FrostedApp(home: child),
    messageFields: {
      for (final variant in FrostedComposerVariant.values)
        'composer, ${variant.name}': (words) => FrostedComposer(
          controller: words,
          variant: variant,
          onSend: (_) {},
        ),
    },
  );
}
