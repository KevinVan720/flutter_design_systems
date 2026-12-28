part of '../stint_civic.dart';

/// A project's files in their folders.
class _FileTree extends StatefulWidget {
  const _FileTree(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  State<_FileTree> createState() => _FileTreeState();
}

class _FileTreeState extends State<_FileTree> {
  static String _pathOf(ProjectFile file) =>
      '${file.folder.$1}/${file.name.$1}';

  late final byPath = {for (final file in widget.files) _pathOf(file): file};
  late final folders = {
    for (final file in widget.files) file.folder.$1: file.folder,
  };
  late final tree = RawTreeController<String>(
    roots: [...folders.keys],
    expanded: {...folders.keys},
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in byPath.entries)
        if (file.folder.$1 == node) path,
    ],
  );

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CivicTree<String>(
      controller: tree,
      semanticLabel: w.files,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
      iconOf: (node) => context.kit.sign(switch (byPath[node]) {
        final file? => fileSign(file.kind),
        null => StudioSign.folder,
      }),
      onActivate: (node) {
        if (byPath[node] case final file?) widget.onChosen(file);
      },
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: context.civicTheme.border),
          ),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: file.picture == null
                ? Icon(
                    file.kind == AttachmentKind.document
                        ? LucideIcons.fileText
                        : LucideIcons.image,
                    size: 20,
                  )
                : Semantics(
                    label: context.words.text(file.name),
                    image: true,
                    child: Image(image: file.picture!, fit: BoxFit.cover),
                  ),
          ),
        ),
        if (file.uploading)
          SizedBox(
            width: 36,
            child: CivicProgressBar(
              label: Semantics(
                label: context.words.text(file.name),
                child: const SizedBox.shrink(),
              ),
              value: file.sent,
            ),
          ),
      ],
    ),
  );
}

/// A form over the page: from the foot of a phone, in the middle of a wider
/// window.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  // Its own height, and it scrolls where the window is lower.
  final page = _InCard(true, child: Builder(builder: builder));
  return context.isPhone
      ? showCivicBottomSheet<T>(
          context: context,
          title: Text(title),
          builder: (_) => page,
        )
      : showCivicDialog<T>(
          context: context,
          builder: (dialog) => CivicDialog(
            title: Row(
              children: [
                Expanded(child: Text(title)),
                _Sign(
                  LucideIcons.x,
                  label: RawWidgetsLocalizations.of(dialog).closeButtonLabel,
                  onPressed: () => Navigator.maybePop(dialog),
                ),
              ],
            ),
            content: page,
          ),
        );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.first,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int first;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.first);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = CivicTheme.of(context);
    final w = widget.c.words;
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(
                a.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
                color: theme.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: context.civicText.bodySmall.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final w = c.words;
    final files = widget.files;
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          void remove() {
            Navigator.pop(ctx);
            widget.onRemove(a);
          }

          void shut() => Navigator.pop(ctx);
          return CivicDialog(
            title: Text(w.text(a.name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                CivicCarousel(
                  controller: pager,
                  itemCount: files.length,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                ),
                Text(
                  '${w.fileSize(a.size)}${w.dot}'
                  '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                  style: context.civicText.bodySmall,
                ),
              ],
            ),
            actions: [
              CivicButton(onPressed: shut, child: Text(w.close)),
              CivicButton.secondary(
                isDestructiveAction: true,
                onPressed: remove,
                child: Text(w.removeFile),
              ),
            ],
          );
        },
      ),
    );
  }
}
