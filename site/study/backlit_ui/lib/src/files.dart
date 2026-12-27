part of '../stint_backlit.dart';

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
  late final tree = BacklitTreeController<String>(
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
    return BacklitTree<String>(
      controller: tree,
      semanticLabel: w.files,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
      iconOf: (node, {required expanded}) => BacklitIcon(
        _signs[switch (byPath[node]) {
          final file? => fileSign(file.kind),
          null => StudioSign.folder,
        }]!,
      ),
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
        SizedBox.square(
          dimension: 48,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Semantics(
              image: file.picture != null,
              label: file.picture == null
                  ? null
                  : context.words.text(file.name),
              child: AttachmentPicture(
                file,
                fallback: ColoredBox(
                  color: context.lit.colors.raised,
                  child: Center(
                    child: BacklitIcon(
                      file.kind == AttachmentKind.document
                          ? _text
                          : BacklitIcons.picture,
                      size: 22,
                      color: context.lit.colors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (file.uploading) const BacklitSpinner(size: 22),
      ],
    ),
  );
}

/// A sheet: from the foot of a phone, in the middle of a wider window.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => context.isPhone
    ? showBacklitBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: (_) => Builder(builder: builder),
      )
    : showBacklitDialog<T>(
        context: context,
        builder: (_) => BacklitDialog(
          title: Text(title),
          content: Builder(builder: builder),
        ),
      );

/// A task's files, one at a time: a swipe, the arrow keys or the buttons
/// beside them turn to the next. A file there is no picture of says what it
/// is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = BacklitCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = BacklitTheme.of(context);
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
            spacing: 10,
            children: [
              BacklitIcon(
                a.kind == AttachmentKind.document
                    ? _text
                    : BacklitIcons.picture,
                size: 28,
                color: theme.colors.inkMuted,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.c.words, files = widget.files;
    final theme = BacklitTheme.of(context);
    final width = viewerWidth(context, chrome: 330, inset: 80, widest: 720);
    return ViewerKeys(
      pager: pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          return BacklitDialog(
            style: BacklitStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(a.name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  w.addedBy(
                    widget.c.personName(a.person),
                    a.at,
                    widget.c.repository.now(),
                  ),
                  style: theme.textTheme.secondary,
                ),
                BacklitCarousel(
                  controller: pager,
                  itemCount: files.length,
                  height: width * 3 / 4,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                ),
              ],
            ),
            actions: [
              BacklitButton(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onRemove(a);
                },
                child: Text(w.removeFile),
              ),
              BacklitButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(w.close),
              ),
            ],
          );
        },
      ),
    );
  }
}
