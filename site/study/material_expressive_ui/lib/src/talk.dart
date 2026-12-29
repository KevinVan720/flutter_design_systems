part of '../stint_material_expressive.dart';

/// A talk over its field. It runs over the page's margins, but for its end
/// where something stands [beside] it.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final over = -_Page.marginOf(context);
    // The page has made room for the keyboard already.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: beside ? 0 : over,
          top: -8,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: talk),
              // What was done is said over the field, not on it.
              RawToasterKeepClear(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    -over,
                    6,
                    -over,
                    (context.isPhone ? 8 : 20) +
                        (keyboard ? 0 : MediaQuery.paddingOf(context).bottom),
                  ),
                  child: field,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The ground of what one writes in a talk.
class _ComposerBox extends StatelessWidget {
  const _ComposerBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.surfaceContainerHigh,
      shape: _round(28),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    ),
  );
}

/// The field of a talk, with the microphone while it is empty and the arrow
/// that sends once it is not.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, w = context.words;
    final style = context.type.bodyLarge.copyWith(color: colors.onSurface);
    return _ComposerBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 8, 12),
              child: RawEnterToSend(
                controller: controller,
                onSend: _send,
                child: RawTextField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText: hint,
                  minLines: 1,
                  maxLines: 6,
                  style: style,
                  cursorColor: colors.primary,
                  selectionColor: colors.primary.withValues(alpha: .3),
                  builder: (context, field) => RawTextFieldHint(
                    field: field,
                    hint: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final empty = controller.text.trim().isEmpty;
              return OnLastLine(
                style: style,
                room: 12,
                child: empty && onVoice != null
                    ? ExpressiveIconButton(
                        const ExpressiveIcon(ExpressiveSymbols.mic),
                        tooltip: w.speak,
                        onPressed: onVoice,
                      )
                    : ExpressiveIconButton.filled(
                        const ExpressiveIcon(ExpressiveSymbols.arrowUpward),
                        tooltip: w.send,
                        onPressed: empty ? null : _send,
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}
