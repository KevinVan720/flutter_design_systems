# File upload: `StreamlineFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`StreamlineFileUpload(…)`

- `required VoidCallback? onPressed`: Opens the picker; null disables the box.
- `required String buttonLabel`: The key's words.
- `List<String> files = const []`: The files' names.
- `ValueChanged<int>? onRemoved`: Called with the index of a file to take away; null shows no keys.
- `String? label`: The words over it.
- `String? message`: What it takes ('PDF or PNG, up to 10 MB').
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool dragging = false`: Whether a dragged file is over the plate: the lamp in its corner, where an error's jewel stands, lights until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:streamline_ui/streamline_ui.dart';
import 'package:web/web.dart' as web;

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
      child: StreamlineFileUpload(
        label: 'Attachment',
        buttonLabel: 'Choose file',
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
