# File upload: `NeumorphicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`NeumorphicFileUpload(…)`

- `Widget? title`: Identifies the attachment field.
- `Widget? hint`: What the well takes: kinds and sizes.
- `Widget? buttonLabel`: The chooser button's text; null says 'Choose files'.
- `VoidCallback? onPressed`: Opens the browser’s file chooser.
- `bool active = false`: Whether files are being held over the well.
- `bool acceptsDrops = true`: Whether the app takes files dropped on the well.
- `List<String> files = const []`: Files already selected.
- `ValueChanged<int>? onRemove`: Removes the chosen file from this example.
- `String? errorText`: What is wrong, said under the drop area as a field says it: the look's error mark leads the words, and a screen reader hears the drop area as invalid, the words as its hint.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:neumorphism_ui/neumorphism_ui.dart';

class AttachFile extends StatefulWidget {
  const AttachFile({super.key});
  @override
  State<AttachFile> createState() => _AttachFileState();
}

class _AttachFileState extends State<AttachFile> {
  web.File? attachment;
  void chooseFile() {
    final input = web.HTMLInputElement()..type = 'file';
    input.onChange.first.then((_) {
      final file = input.files?.item(0);
      if (mounted && file != null) setState(() => attachment = file);
    });
    input.click();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: NeumorphicFileUpload(
        title: Text('Attachment'),
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
