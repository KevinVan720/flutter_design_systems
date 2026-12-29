# File upload: `TermFileField`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`TermFileField(…)`

- `required List<String> files`: Files already selected.
- `required VoidCallback? onBrowse`: Opens the browser’s file chooser.
- `ValueChanged<int>? onRemoved`: Removes the chosen file from this example.
- `String? labelText`: Identifies the attachment field.
- `String? hintText`: What it says with no file.
- `String? helperText`: Help, dim, under the box.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? hint`: The hint as a widget, in place of `hintText`.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `String? errorText`: What is wrong, under the box after a `✗` in place of the help, the box in the danger colour, as a field's error; a screen reader hears the field as invalid.
- `bool dragging = false`: Whether a dragged file is over the box: its frame doubles in the accent, as a field's does with focus, until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermFileField(
        labelText: 'Attachment',
        onBrowse: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
