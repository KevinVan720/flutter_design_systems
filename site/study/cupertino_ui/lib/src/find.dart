part of '../stint_cupertino.dart';

/// Something there is to find: its name, what is said under it, and what else
/// it is found by.
class _Found<T> {
  const _Found(
    this.value,
    this.label, {
    this.leading,
    this.facts,
    this.also = const [],
  });

  final T value;
  final String label;
  final Widget? leading;
  final String? facts;
  final List<String> also;

  bool answers(String words) => [
    label,
    ?facts,
    ...also,
  ].any((text) => text.toLowerCase().contains(words));
}

/// iOS's search over [groups], by their names: over the whole of a phone, and on
/// a wide window from its top, as Spotlight's. It comes back with what was
/// chosen.
Future<T?> _find<T>(
  BuildContext context, {
  required String hint,
  required String nothing,
  required Map<String, List<_Found<T>>> groups,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
  barrierColor: context.ios(kCupertinoModalBarrierColor),
  transitionDuration: context.still
      ? Duration.zero
      : const Duration(milliseconds: 200),
  transitionBuilder: (context, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
  pageBuilder: (context, _, _) {
    final view = _FindView<T>(hint: hint, nothing: nothing, groups: groups);
    final size = MediaQuery.sizeOf(context);
    return DefaultTextStyle(
      style: context.type(17),
      child: context.isPhone
          ? ColoredBox(
              color: context.ios(stintCupertinoGround),
              child: SafeArea(bottom: false, child: view),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
                child: SizedBox(
                  width: math.min(
                    620 *
                        MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                    size.width - 48,
                  ),
                  height: math.min(620, size.height - 96),
                  child: _Raised(
                    radius: 18,
                    child: ColoredBox(
                      color: context.ios(stintCupertinoGround),
                      child: view,
                    ),
                  ),
                ),
              ),
            ),
    );
  },
);

class _FindView<T> extends StatefulWidget {
  const _FindView({
    required this.hint,
    required this.nothing,
    required this.groups,
  });

  final String hint, nothing;
  final Map<String, List<_Found<T>>> groups;

  @override
  State<_FindView<T>> createState() => _FindViewState<T>();
}

class _FindViewState<T> extends State<_FindView<T>> {
  final words = TextEditingController();
  final chosen = GlobalKey();

  /// The row Enter takes; the arrows move it.
  int at = 0;

  @override
  void dispose() {
    words.dispose();
    super.dispose();
  }

  void _move(int by, int count) {
    if (count == 0) return;
    setState(() => at = (at + by) % count);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chosen.currentContext case final row?) {
        Scrollable.ensureVisible(
          row,
          alignmentPolicy: by > 0
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sought = words.text.toLowerCase().trim();
    final groups = {
      for (final MapEntry(key: name, value: all) in widget.groups.entries)
        name: [
          for (final one in all)
            if (one.answers(sought)) one,
        ],
    }..removeWhere((_, found) => found.isEmpty);
    final found = [for (final group in groups.values) ...group];
    void take(T value) => Navigator.pop(context, value);
    void takeChosen() {
      if (found.isNotEmpty) take(found[at].value);
    }

    // A finger has no arrows to move it with.
    final marks = !context.isPhone;
    var i = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            12,
            context.isPhone ? 0 : 16,
            8,
          ),
          child: Row(
            children: [
              Expanded(
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                        _move(1, found.length),
                    const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                        _move(-1, found.length),
                  },
                  child: RawEnterToSend(
                    controller: words,
                    onSend: takeChosen,
                    child: _Clearable(
                      words,
                      (_) => setState(() => at = 0),
                      (padding) => CupertinoSearchTextField(
                        controller: words,
                        autofocus: true,
                        placeholder: widget.hint,
                        style: context.type(17),
                        suffixMode: OverlayVisibilityMode.never,
                        padding: padding,
                        onChanged: (_) => setState(() => at = 0),
                        onSubmitted: (_) => takeChosen(),
                      ),
                    ),
                  ),
                ),
              ),
              if (context.isPhone)
                _Plain(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  least: const Size.square(44),
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.words.cancel),
                ),
            ],
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      widget.nothing,
                      style: context.type(17).copyWith(color: context.quiet),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    24 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final MapEntry(key: name, value: group)
                          in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                          child: _Heading(name, small: true),
                        ),
                        _Rows([
                          for (final one in group)
                            _row(one, on: i++ == at && marks, onTap: take),
                        ]),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _row(
    _Found<T> one, {
    required bool on,
    required ValueChanged<T> onTap,
  }) => _Row(
    key: on ? chosen : null,
    leading: ExcludeSemantics(child: one.leading),
    title: one.label,
    facts: one.facts,
    selected: on,
    trailing: const SizedBox.shrink(),
    onPressed: () => onTap(one.value),
  );
}
