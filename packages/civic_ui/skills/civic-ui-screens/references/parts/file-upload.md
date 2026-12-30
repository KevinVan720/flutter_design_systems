# File upload: `CivicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`CivicFileUpload(…)`

- `required String chooseLabel`: The label of the button, such as "Choose file".
- `required String emptyLabel`: The text while there is no file, such as "No file chosen".
- `required VoidCallback? onChoose`: Called to choose a file; null disables it.
- `String? removeLabel`: The label of the link that removes the file.
- `VoidCallback? onRemoved`: Called to remove the file; null shows no link.
- `String? fileName`: The name of the chosen file; null for none.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `bool isError = false`: Whether it has a red border without an error text of its own.
- `bool dragging = false`: Whether a file is dragged over it.
- `FocusNode? focusNode`: The focus node of the button; null creates one.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:civic_ui/civic_ui.dart';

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
      child: CivicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        chooseLabel: 'Choose a file',
        emptyLabel: 'No file selected',
        fileName: attachment?.name,
        removeLabel: 'Remove',
        onRemoved: () => setState(() => attachment = null),
      ),
    ),
  );
}
```
