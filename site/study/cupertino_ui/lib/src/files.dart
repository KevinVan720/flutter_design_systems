part of '../stint_cupertino.dart';

/// A project's files in their folders.
class _Files extends StatelessWidget {
  const _Files(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  static const _hues = {
    FileKind.text: CupertinoColors.systemBlue,
    FileKind.map: CupertinoColors.systemGreen,
    FileKind.plate: CupertinoColors.systemOrange,
    FileKind.sheet: CupertinoColors.systemTeal,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final folders = {for (final file in files) file.folder.$1: file.folder};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final folder in folders.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: _Heading(w.text(folder), small: true),
          ),
          _Rows([
            for (final file in files)
              if (file.folder.$1 == folder.$1)
                _Row(
                  leading: ExcludeSemantics(
                    child: _Tinted(
                      _signs[fileSign(file.kind)]!,
                      _hues[file.kind]!,
                      size: 30,
                      round: false,
                    ),
                  ),
                  title: w.text(file.name),
                  selected: file == chosen,
                  onPressed: () => onChosen(file),
                ),
          ]),
        ],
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
    final icon = ColoredBox(
      color: context.ios(CupertinoColors.systemGrey5),
      child: Center(
        child: Icon(
          file.kind == AttachmentKind.document
              ? CupertinoIcons.doc_text
              : CupertinoIcons.photo,
          size: 20,
          color: context.quiet,
        ),
      ),
    );
    return SizedBox(
      width: 34,
      height: 34,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (file.picture == null)
              icon
            else
              Semantics(
                image: true,
                label: context.words.text(file.name),
                child: AttachmentPicture(file, fallback: icon),
              ),
            if (file.uploading)
              ColoredBox(
                color: context
                    .ios(CupertinoColors.systemBackground)
                    .withValues(alpha: .7),
                child: Center(
                  child: CupertinoActivityIndicator.partiallyRevealed(
                    radius: 11,
                    progress: file.sent.clamp(0.0, 1.0),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Where files are chosen, or dropped where a mouse carries them.
class _Upload extends StatelessWidget {
  const _Upload({
    required this.label,
    required this.hint,
    required this.over,
    required this.onPressed,
  });

  final String label, hint;
  final bool over;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _Press(
    label: label,
    hint: hint,
    onPressed: onPressed,
    builder: (context, pressed) => _FieldGround(
      lit: over || pressed ? context.accent.withValues(alpha: .15) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            // As wide as the marks of the files under it.
            SizedBox(
              width: 34,
              child: Icon(
                CupertinoIcons.paperclip,
                size: 24,
                color: context.accent,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.type(17).copyWith(color: context.accentInk),
                  ),
                  Text(
                    hint,
                    style: context.type(14).copyWith(color: context.quiet),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or the buttons under
/// them turn to the next.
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
  final RawCarouselController pager;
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

  Widget _slide(Attachment file) {
    final w = widget.c.words;
    return Semantics(
      label: w.text(file.name),
      image: file.picture != null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: context.ios(CupertinoColors.secondarySystemGroupedBackground),
          child: AttachmentPicture(
            file,
            fit: BoxFit.contain,
            fallback: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(
                    file.kind == AttachmentKind.document
                        ? CupertinoIcons.doc_text
                        : CupertinoIcons.photo,
                    size: 44,
                    color: context.quiet,
                  ),
                  Text(
                    '${fileType(file)}${w.dot}${w.noPreview}',
                    textAlign: TextAlign.center,
                    style: context.type(15).copyWith(color: context.quiet),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files, kit = context.kit;
    final words = RawWidgetsLocalizations.of(context);
    Widget turn(IconData icon, String label, VoidCallback? act) => _Plain(
      least: const Size.square(44),
      onPressed: act,
      child: Icon(icon, size: 22, semanticLabel: label),
    );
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
                builder: (context, box) => RawCarousel(
                  controller: widget.pager,
                  itemCount: files.length,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                  layoutBuilder: (_, viewport, controls) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height:
                            math.min(
                              box.maxWidth,
                              viewerWidth(context, chrome: 360, inset: 96),
                            ) *
                            3 /
                            4,
                        child: viewport,
                      ),
                      if (controls.count > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            turn(
                              CupertinoIcons.chevron_back,
                              words.previousImageTooltip,
                              controls.previous,
                            ),
                            Text(
                              w.fileOf(controls.page + 1, controls.count),
                              style: context.type(15),
                            ),
                            turn(
                              CupertinoIcons.chevron_forward,
                              words.nextImageTooltip,
                              controls.next,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              Center(
                child: Facts([
                  w.fileSize(file.size),
                  w.addedBy(
                    c.personName(file.person),
                    file.at,
                    c.repository.now(),
                  ),
                ]),
              ),
              StintPair(
                first: kit.button(
                  context,
                  w.removeFile,
                  () {
                    Navigator.pop(context);
                    widget.onRemove(file);
                  },
                  act: StudioAct.danger,
                  wide: true,
                ),
                second: kit.button(
                  context,
                  w.close,
                  () => Navigator.pop(context),
                  wide: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The pictures of a talk over the whole window, on black as Photos has them.
void _showPictures(
  BuildContext context,
  List<RawViewerImage> pictures,
  int first,
) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) => themes.wrap(
    CupertinoTheme(
      data: CupertinoTheme.of(context).copyWith(brightness: Brightness.dark),
      child: DefaultTextStyle(
        style: context.type(17).copyWith(color: CupertinoColors.white),
        child: child,
      ),
    ),
  );
  navigator.push(
    RawImageViewerRoute(
      images: pictures,
      initialIndex: first,
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final side = size.width >= 700 ? 80.0 : 0.0;
        return EdgeInsets.fromLTRB(
          math.max(side, edge.left),
          edge.top + 56,
          math.max(side, edge.right),
          edge.bottom + 16,
        );
      },
      loadingBuilder: (context, progress) =>
          dressed(const CupertinoActivityIndicator(radius: 14)),
      errorBuilder: (context, retry) =>
          dressed(_Plain(onPressed: retry, child: Text(context.words.retry))),
      layoutBuilder: (context, details, pictures) =>
          dressed(_Pictures(details, pictures)),
    ),
  );
}

class _Pictures extends StatelessWidget {
  const _Pictures(this.details, this.pictures);

  final RawImageViewerDetails details;
  final Widget pictures;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final image = details.image;
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: context.still
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: child,
        ),
      ),
    );
    Widget key(IconData icon, String label, VoidCallback? act) => _Plain(
      least: const Size.square(44),
      onPressed: act,
      child: Icon(icon, size: 24, semanticLabel: label),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: const ColoredBox(color: CupertinoColors.black),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    key(
                      CupertinoIcons.xmark,
                      words.closeButtonLabel,
                      details.close,
                    ),
                    Expanded(
                      // The picture says both to a screen reader.
                      child: ExcludeSemantics(
                        child: Column(
                          children: [
                            if (image.title case final title?)
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            if (details.count > 1)
                              Text(
                                words.positionLabel(
                                  details.index + 1,
                                  details.count,
                                ),
                                style: const TextStyle(fontSize: 13),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (details.hasMouse) ...[
                      key(
                        CupertinoIcons.zoom_out,
                        words.zoomOutTooltip,
                        details.zoomOut,
                      ),
                      key(
                        CupertinoIcons.zoom_in,
                        words.zoomInTooltip,
                        details.zoomIn,
                      ),
                    ] else
                      const SizedBox(width: 44),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1)
          for (final (align, icon, label, act) in [
            (
              AlignmentDirectional.centerStart,
              CupertinoIcons.chevron_back,
              words.previousImageTooltip,
              details.previous,
            ),
            (
              AlignmentDirectional.centerEnd,
              CupertinoIcons.chevron_forward,
              words.nextImageTooltip,
              details.next,
            ),
          ])
            Align(
              alignment: align,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: shown(key(icon, label, act)),
              ),
            ),
      ],
    );
  }
}
