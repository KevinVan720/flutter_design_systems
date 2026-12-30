part of '../stint_ant_design.dart';

/// A project's files in their folders; a press shows one beside them.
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
  late final tree =
      AntTreeController<String>(
          roots: [...folders.keys],
          expanded: folders.keys,
          childrenOf: (node) => [
            for (final MapEntry(key: path, value: file) in byPath.entries)
              if (file.folder.$1 == node) path,
          ],
        )
        ..select(_pathOf(widget.chosen))
        ..addListener(_choose);

  void _choose() {
    final file = byPath[tree.selected.firstOrNull];
    if (file != null && file != widget.chosen) widget.onChosen(file);
  }

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return AntTree<String>(
      semanticLabel: w.files,
      controller: tree,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
      iconOf: (node, {required expanded}) =>
          context.kit.sign(switch (byPath[node]) {
            final file? => fileSign(file.kind),
            null => StudioSign.folder,
          }),
    );
  }
}

/// A file's picture, or its kind; on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final icon = AntIcon(
      file.kind == AttachmentKind.document
          ? AntIcons.fileTextOutlined
          : AntIcons.fileImageOutlined,
      size: 28,
      color: context.colors.primary.base,
    );
    return SizedBox.square(
      dimension: 48,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (file.picture == null)
            Center(child: icon)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(
                AntTheme.of(context).desktop.corners.sm,
              ),
              child: AttachmentPicture(file, fallback: Center(child: icon)),
            ),
          if (file.uploading)
            Center(
              child: AntProgress.circle(
                value: file.sent,
                dimension: 24,
                showInfo: false,
              ),
            ),
        ],
      ),
    );
  }
}

/// A sheet: on a phone from its foot, on a wider window a dialog.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 520,
}) => context.isPhone
    ? showAntPopup<T>(
        context: context,
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 48, 12),
              child: Semantics(
                header: true,
                namesRoute: true,
                child: DefaultTextStyle(
                  style: context.type.heading5,
                  child: title,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  16 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: _InCard(side: 16, child: Builder(builder: builder)),
              ),
            ),
          ],
        ),
      )
    : showAntModal<T>(
        context: context,
        builder: (context) => AntModal(
          title: title,
          width: width,
          child: _InCard(child: Builder(builder: builder)),
        ),
      );

/// A task's files, one at a time: a swipe, the arrow keys or the arrows over
/// them turn to the next, and the marks under them say where it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.pager,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;

  /// The file in view; the sheet's title follows it. The viewer disposes it.
  final AntCarouselController pager;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  @override
  void dispose() {
    widget.pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final kit = context.kit, colors = context.colors;
    return ViewerKeys(
      pager: widget.pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: widget.pager,
        builder: (context, _) {
          final file = files[widget.pager.page.clamp(0, files.length - 1)];
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              LayoutBuilder(
                builder: (context, box) => AntCarousel(
                  controller: widget.pager,
                  semanticLabel: w.attachments,
                  showArrows: !context.isPhone && files.length > 1,
                  // As large as the window leaves room for.
                  height: math.min(
                    box.maxWidth * 3 / 4,
                    math.max(160, MediaQuery.sizeOf(context).height - 380),
                  ),
                  itemCount: files.length,
                  itemBuilder: (context, i) => Semantics(
                    label: w.text(files[i].name),
                    image: files[i].picture != null,
                    child: ColoredBox(
                      color: colors.fillQuaternary,
                      child: AttachmentPicture(
                        files[i],
                        fit: BoxFit.contain,
                        fallback: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              AntIcon(
                                files[i].kind == AttachmentKind.document
                                    ? AntIcons.fileTextOutlined
                                    : AntIcons.fileImageOutlined,
                                size: 40,
                                color: colors.primary.base,
                              ),
                              Facts([fileType(files[i]), w.noPreview]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Facts([
                w.fileSize(file.size),
                w.addedBy(
                  c.personName(file.person),
                  file.at,
                  c.repository.now(),
                ),
              ]),
              kit.ways(
                context,
                other: (
                  w.removeFile,
                  () {
                    Navigator.pop(context);
                    widget.onRemove(file);
                  },
                ),
                main: (w.close, () => Navigator.pop(context)),
              ),
            ],
          );
        },
      ),
    );
  }
}
