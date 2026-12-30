# File upload: `Fluent2FileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`Fluent2FileUpload(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? label`: The title; "Drag files here" in the app's language when null.
- `Widget? hint`: A second text, such as "PDF, up to 10 MB".
- `Widget? browseLabel`: The text of the link; "Browse files" in the app's language when null.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool dragging = false`: Whether a dragged file is over it.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2FileUpload(label: Text('Attachment'), onPressed: chooseFile),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}
```
