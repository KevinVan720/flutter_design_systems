import 'package:spectrum_ui/spectrum_ui.dart';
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
      child: SpectrumDropZone(
        child: switch (attachment) {
          null => SpectrumIllustratedMessage(
            illustration: const SpectrumIllustration(
              SpectrumIllustrations.cloudUpload,
            ),
            title: const Text('Add an attachment'),
            message: const Text('One file, up to 10 MB'),
            actions: [
              SpectrumButton(
                onPressed: chooseFile,
                child: const Text('Choose file'),
              ),
            ],
          ),
          final file => SpectrumIllustratedMessage(
            illustration: const SpectrumIllustration(
              SpectrumIllustrations.fileText,
            ),
            title: Text(file.name),
            actions: [
              SpectrumButton(
                variant: SpectrumButtonVariant.secondary,
                onPressed: () => setState(() => attachment = null),
                child: const Text('Remove'),
              ),
            ],
          ),
        },
      ),
    ),
  );
}
