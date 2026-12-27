part of '../stint_ledger.dart';

/// A project's files under the names of their folders, the [chosen] one marked.
class _Folders extends StatelessWidget {
  const _Folders(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LedgerSpacing.s24,
      children: [
        for (final folder in {for (final file in files) file.folder})
          kit.list(
            context,
            title: w.text(folder),
            rows: [
              for (final file in files)
                if (file.folder == folder)
                  kit.row(
                    context,
                    leading: kit.sign(
                      fileSign(file.kind),
                      size: LedgerIconSize.i18,
                      color: context.ledgerTheme.textSecondary,
                    ),
                    title: w.text(file.name),
                    facts: [
                      crew.shortName(file.who),
                      crew.stamp(file.at),
                    ].join(w.dot),
                    selected: file == chosen,
                    opensHere: true,
                    onPressed: () => onChosen(file),
                  ),
            ],
          ),
      ],
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final corners = BorderRadius.circular(
      t.shapeScheme.corners.radius(RawCorner.extraSmall),
    );
    return SizedBox(
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A file with no picture shows its kind's sign in the frame a picture
          // stands in, so the thumbnails keep one column.
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: corners,
                border: Border.all(color: t.border),
              ),
              child: AttachmentPicture(
                file,
                fallback: Center(
                  child: Icon(
                    file.kind == AttachmentKind.document
                        ? LucideIcons.fileText
                        : LucideIcons.image,
                    size: LedgerIconSize.i20,
                    color: t.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          if (file.uploading)
            LedgerProgressRing(
              label: Text(context.words.uploading(file.sent)),
              value: file.sent,
            ),
        ],
      ),
    );
  }
}

/// A task's files over the page.
void showFilesIn(
  BuildContext context,
  List<Attachment> files,
  int first, {
  required ValueChanged<Attachment> onRemove,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  LedgerSheet.pageRoute<void>(
    context: context,
    confirm: true,
    builder: (_) => _Viewer(
      c: context.crew.c,
      files: files,
      start: first,
      onRemove: onRemove,
    ),
  ),
);

/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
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
    final theme = context.ledgerTheme;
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
                style: theme.meta.copyWith(color: theme.textSecondary),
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
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = context.ledgerTheme;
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
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                builder: (_, box) => phone
                    ? RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // A phone swipes; the look's dots say where it is, or, when
                        // they cannot all fit, the words do.
                        layoutBuilder: (_, viewport, controls) => Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            // Its corners the look's carousel's, as on a desktop.
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  theme.shapeScheme.corners.radius(
                                    RawCorner.small,
                                  ),
                                ),
                                child: viewport,
                              ),
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              LedgerPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.meta.copyWith(
                                  color: theme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      )
                    : LedgerCarousel(
                        controller: pager,
                        itemCount: files.length,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.meta.copyWith(color: theme.textSecondary),
              ),
            ],
          );
          // Ledger's dialog shares its card's width between its acts at any
          // window: on a phone the pair already fills the row.
          return LedgerDialog(
            // On a desk the card grows from its 360 to the picture's measure.
            style: LedgerStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(phone ? 0 : width + 48, 0),
              ),
            ),
            title: Text(w.text(a.name)),
            actions: [
              LedgerDialogAction(
                w.removeFile,
                isDestructiveAction: true,
                onPressed: remove,
              ),
              LedgerDialogAction(
                w.close,
                isDefaultAction: true,
                onPressed: shut,
              ),
            ],
            children: [
              // The look's dialog gives its content no less than it asks, so the
              // content keeps to the window and scrolls when large text needs it.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    160,
                    MediaQuery.sizeOf(context).height -
                        80 -
                        MediaQuery.textScalerOf(context).scale(184),
                  ),
                ),
                child: SingleChildScrollView(child: body),
              ),
            ],
          );
        },
      ),
    );
  }
}
