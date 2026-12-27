import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class DeleteDraft extends StatefulWidget {
  const DeleteDraft({super.key});
  @override
  State<DeleteDraft> createState() => _DeleteDraftState();
}

class _DeleteDraftState extends State<DeleteDraft> {
  var deleted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
          const SizedBox(height: 12),
          if (deleted)
            RetroDesktopButton(
              Text('Undo'),
              onPressed: () => setState(() => deleted = false),
            )
          else
            RetroDesktopHoldToConfirm(
              label: 'Hold to delete',
              isDestructiveAction: true,
              onConfirm: () => setState(() => deleted = true),
            ),
        ],
      ),
    ),
  );
}
