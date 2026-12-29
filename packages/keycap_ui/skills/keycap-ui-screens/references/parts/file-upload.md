# File upload: `KeycapDropZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`KeycapDropZone(…)`

- `required Widget label`: What goes in it.
- `required VoidCallback? onPressed`: Opens a file picker; null turns it off.
- `Widget? buttonLabel`: The key's text: what it chooses (Choose a file, Add a photo).
- `Widget? hint`: Smaller text under `label` (the kinds and size it takes).
- `Widget? icon`: The glyph; an upload arrow when null.
- `bool active = false`: Whether a file is being dragged over it.
- `String? errorText`: What is wrong, under the zone in the danger ink as a field writes it: the zone's well takes the danger edge and a screen reader hears it as invalid, the words as its hint.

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
