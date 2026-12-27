part of '../stint_hyper_design.dart';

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
  late final pager = HyperCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = HyperTheme.of(context);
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
              HyperIcon(
                a.kind == AttachmentKind.document
                    ? HyperIcons.document
                    : HyperIcons.picture,
                size: 36,
                weight: 1.4,
                color: theme.colors.mark,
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
    final theme = HyperTheme.of(context);
    final width = viewerWidth(context, chrome: 330, inset: 80, widest: 720);
    return ViewerKeys(
      pager: pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          return HyperDialog(
            style: HyperStyle(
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
                HyperCarousel(
                  controller: pager,
                  itemCount: files.length,
                  height: width * 3 / 4,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                ),
              ],
            ),
            actions: [
              HyperButton(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onRemove(a);
                },
                child: Text(w.removeFile),
              ),
              HyperButton(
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
