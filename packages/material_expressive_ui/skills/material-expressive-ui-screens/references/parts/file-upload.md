# File upload: `ExpressiveFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ExpressiveFileUpload(…)`

- `required String labelText`: Identifies the attachment field.
- `required VoidCallback? onBrowse`: Opens the browser’s file chooser.
- `String? helperText`: What it takes, under the label: `PDF or JPG, up to 10 MB`; none when null.
- `Widget? browseLabel`: The button's text; `Choose files` when null.
- `bool dragging = false`: Whether a drag carrying files hovers over the area (the app's drop target sets it).
- `String? errorText`: What is wrong with the last drop or choice, under the area; none when null.
- `List<ExpressiveChosenFile> files = const <ExpressiveChosenFile>[]`: Files already selected.
- `ValueChanged<int>? onRemove`: Removes the chosen file from this example.
- `String? semanticLabel`: What a screen reader calls the area; `File input` when null.
- `FocusNode? focusNode`: The browse button's focus node; one is made when null.
- `bool autofocus = false`: Whether the browse button takes focus when first built.

## Its pieces

`ExpressiveChosenFile(name, …)`

- `String name`: The file's name: `receipt.pdf`.
- `Widget? detail`: A second line: its size or type; none when null.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveFileUpload(
        labelText: 'Attachment',
        onBrowse: chooseFile,
        files: [
          if (attachment case final file?) ExpressiveChosenFile(file.name),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
