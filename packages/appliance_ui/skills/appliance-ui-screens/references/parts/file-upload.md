# File upload: `ApplianceDropZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ApplianceDropZone(…)`

- `required Widget label`: Identifies the attachment field.
- `required VoidCallback? onPressed`: Opens the browser’s file chooser.
- `String? buttonLabel`: The key's legend; null says `ApplianceLocalizations.chooseFileLabel` ("Choose a file").
- `Widget? hint`: What it takes ("PNG or JPG, up to 10 MB").
- `Widget? icon`: The glyph beside the lamp, over the text; null: the upload glyph.
- `bool active = false`: Whether a file is being dragged over it.
- `String? errorText`: What is wrong with the file, under the zone beside a red lamp, as a text field shows it; the zone's key says it is invalid.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceDropZone(label: Text('Attachment'), onPressed: chooseFile),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}
```
