# File upload: `KeycapDropZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`KeycapDropZone(…)`

- `required Widget label`: What the area takes, usually a `Text`.
- `required VoidCallback? onPressed`: Called by the button to choose a file; null disables it.
- `Widget? buttonLabel`: The label of the button; null says "Choose a file", or the text of your own `KeycapLocalizations`.
- `Widget? hint`: A text below the `label`, such as "PNG or JPG, up to 10 MB".
- `Widget? icon`: The icon above the label; null shows one for an upload.
- `bool active = false`: Whether a file is being dragged over it.
- `String? errorText`: The error text under it.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapDropZone(label: Text('Attachment'), onPressed: chooseFile),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}
```
