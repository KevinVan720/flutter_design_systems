# File upload: `CivicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`CivicFileUpload(…)`

- `required String chooseLabel`: The button's words: Choose file.
- `required String emptyLabel`: What stands while none is chosen: No file chosen.
- `required VoidCallback? onChoose`: Opens the browser’s file chooser.
- `String? removeLabel`: The remove link's words.
- `VoidCallback? onRemoved`: Clears the file selection.
- `String? fileName`: Selected filename shown beside the chooser.
- `String? labelText`: Identifies the attachment field.
- `String? helperText`: What file is wanted.
- `String? errorText`: What to fix; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `bool isError = false`: Whether it takes the error edge with no words of its own: an upload under a fieldset's question, which says what is wrong.
- `bool dragging = false`: Whether a dragged file is over the row: a doubled edge in the link colour stands round it, a step out, taking no room, until the file leaves or is let go.
- `FocusNode? focusNode`: The choose button's focus; an error summary's link focuses it.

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
