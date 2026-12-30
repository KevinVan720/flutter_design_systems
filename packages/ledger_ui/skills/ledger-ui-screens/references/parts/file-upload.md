# File upload: `LedgerFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`LedgerFileUpload(…)`

- `required VoidCallback? onPick`: Opens the browser’s file chooser.
- `List<LedgerFile> files = const []`: Files already selected.
- `ValueChanged<LedgerFile>? onRemove`: Removes the chosen file from this example.
- `String? labelText`: Identifies the attachment field.
- `String? hintText`: Text on the picker button.
- `Widget? note`: Optional size or format guidance below the button.
- `String? errorText`: The error text under it, for all files together.
- `bool dragging = false`: Whether a file is being dragged over it.

## Its pieces

`LedgerFile(name, …)`

- `String name`: Its name.
- `required int bytes`: Its size in bytes.
- `double? progress`: How much of it is uploaded, from 0 to 1; null when it is done.
- `String? errorText`: What went wrong; null when nothing did.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:ledger_ui/ledger_ui.dart';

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
      child: LedgerFileUpload(
        labelText: 'Attachment',
        hintText: 'Choose a file',
        note: null,
        onPick: chooseFile,
        files: [
          if (attachment case final file?)
            LedgerFile(file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
