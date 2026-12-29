# File upload: `NothingFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`NothingFileUpload(…)`

- `required VoidCallback? onPressed`: Opens your file picker. Null disables the box.
- `required String buttonLabel`: The text of the button.
- `List<String> files = const []`: The names of the added files.
- `ValueChanged<int>? onRemoved`: Called with the index of the file to remove. Null hides the remove buttons.
- `String? labelText`: The label above the box.
- `String? message`: Which files are accepted, such as "PDF or PNG, up to 10 MB".
- `String? helperText`: Help under the box.
- `String? errorText`: An error message under the box.
- `bool required = false`: Whether a file has to be chosen. The name gets a star.
- `bool dragging = false`: Whether a file is held over the box. Its edge turns black, or white on a dark page.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:nothing_ui/nothing_ui.dart';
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
      child: NothingFileUpload(
        labelText: 'Attachment',
        buttonLabel: 'Choose file',
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
