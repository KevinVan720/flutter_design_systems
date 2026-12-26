import 'package:nothing_ui/nothing_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});

  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? NothingButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : NothingSwipeActions(
            endActions: [
              NothingSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: NothingListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
