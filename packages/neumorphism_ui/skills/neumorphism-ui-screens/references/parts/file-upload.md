# File upload: `NeumorphicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`NeumorphicFileUpload(…)`

- `Widget? title`: The title; null says "Drop files here" in the user's language, or nothing without `acceptsDrops`.
- `Widget? hint`: The text below the title, such as which files can be used.
- `Widget? buttonLabel`: The label of the button; null says "Choose files" in the user's language.
- `VoidCallback? onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `bool active = false`: Whether a file is held over it.
- `bool acceptsDrops = true`: Whether the app accepts dropped files.
- `List<String> files = const []`: The names of the chosen files.
- `ValueChanged<int>? onRemove`: Called with the index in `files` of the one to remove; null shows no buttons for it.
- `String? errorText`: The error text under it.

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
