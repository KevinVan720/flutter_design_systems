part of '../stint_comic.dart';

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
    expanded: folders.keys,
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in byPath.entries)
        if (file.folder.$1 == node) path,
    ],
  )..select(_pathOf(widget.chosen));

  @override
  void didUpdateWidget(_FileTree old) {
    super.didUpdateWidget(old);
    final path = _pathOf(widget.chosen);
    if (!tree.isSelected(path)) tree.select(path);
  }

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String nameOf(String node) => w.text(byPath[node]?.name ?? folders[node]!);
    return ComicPanel(
      child: ComicTreeView<String>(
        semanticLabel: w.files,
        controller: tree,
        labelOf: nameOf,
        labelBuilder: (context, node) => Row(
          spacing: ComicSpace.close,
          children: [
            context.kit.sign(switch (byPath[node]) {
              final file? => fileSign(file.kind),
              null => StudioSign.folder,
            }, size: 18),
            Expanded(
              child: Text(
                nameOf(node),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        onActivate: (node) {
          if (byPath[node] case final file?) widget.onChosen(file);
        },
      ),
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ComicMedia(
          image: file.picture,
          width: 52,
          placeholder: file.picture != null
              ? null
              : ColoredBox(
                  color: context.comicTheme.colors.inset,
                  child: Center(
                    child: Icon(
                      file.kind == AttachmentKind.document
                          ? LucideIcons.fileText
                          : LucideIcons.image,
                      size: 20,
                    ),
                  ),
                ),
        ),
        if (file.uploading)
          ComicCircularProgressIndicator(value: file.sent, size: 28),
      ],
    ),
  );
}

/// A sheet: on a phone it rises from the foot; on a wider window it stands in
/// the middle.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
}) => context.isPhone
    ? showComicBottomSheet<T>(
        context,
        builder: (sheet) => ComicBottomSheet(
          title: title,
          onClose: () => Navigator.pop(sheet),
          child: _InPanel(child: Builder(builder: builder)),
        ),
      )
    : showComicDialog<T>(
        context,
        builder: (_) => ComicDialog(
          title: title,
          content: [_InPanel(child: Builder(builder: builder))],
        ),
      );

/// A task's files, one at a time.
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
  late final pager = RawCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = context.comicTheme;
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
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.type.meta,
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
    final phone = MediaQuery.sizeOf(context).width < 600;
    // The picture's width: the dialog's, unless the window is too short for
    // a frame that wide.
    final width = viewerWidth(context, chrome: 360, inset: 0);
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
          final removeKey = ComicButton(
            icon: const Icon(ComicGlyphs.delete),
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ComicButton.filled(
            onPressed: shut,
            child: Text(w.close),
          );
          return ComicDialog(
            // A file's name is shown as written.
            lettered: false,
            title: Text(w.text(a.name)),
            content: [
              LayoutBuilder(
                builder: (_, box) {
                  // One file to the frame, as tall as the window leaves room
                  // for, on the title's and the keys' edges: no gap at its
                  // end, as a peeking neighbour would need. Where the window
                  // has the room, the frame is the picture's 4 by 3: one
                  // narrower than the frame left navy bars either side, a
                  // second border inside the rim.
                  return ComicCarouselView(
                    controller: pager,
                    semanticLabel: w.attachments,
                    itemWidth: box.maxWidth,
                    height: math.min(box.maxWidth, width) * 3 / 4,
                    style: const ComicStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    children: [for (final f in files) _slide(f)],
                  );
                },
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: ctx.comicTheme.type.meta,
              ),
              if (phone)
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: removeKey),
                    Expanded(child: closeKey),
                  ],
                ),
            ],
            // A phone's pair stands in the panel's column, each half its width;
            // the action bar would set a row at its keys' own width.
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}
