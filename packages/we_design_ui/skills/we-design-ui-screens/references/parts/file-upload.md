# File upload: `WeFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`WeFileUpload(…)`

- `required VoidCallback? onPressed`: Opens the chooser; null turns it off.
- `required String buttonLabel`: The words beside the square.
- `List<String> files = const []`: The names of the files chosen.
- `ValueChanged<int>? onRemoved`: Called with the place of a file whose cross is pressed; null: they stay.
- `String? labelText`: Its name, over it.
- `String? message`: More words under them.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool dragging = false`: Whether a file is held over it.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:we_design_ui/we_design_ui.dart';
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
      child: WeFileUpload(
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
