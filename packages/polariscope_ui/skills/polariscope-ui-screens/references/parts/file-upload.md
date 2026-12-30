# File upload: `PolariscopeFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`PolariscopeFileUpload(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `required String buttonLabel`: The label of the button.
- `List<String> files = const []`: The names of the chosen files.
- `ValueChanged<int>? onRemoved`: Called with the index of the file to remove; null shows no remove buttons.
- `String? label`: The label above it.
- `String? message`: A text beside the button, such as "PDF or PNG, up to 10 MB".
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool dragging = false`: Whether a dragged file is over it.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';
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
      child: PolariscopeFileUpload(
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
