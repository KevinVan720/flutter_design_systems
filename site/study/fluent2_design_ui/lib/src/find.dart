part of '../stint_fluent2_design.dart';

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

/// A search over [groups], by their names: a phone's fills the screen, a wide
/// window's hangs from the bar at its top. It comes back with what was chosen.
Future<T?> _find<T>(
  BuildContext context, {
  required String hint,
  required String nothing,
  required Map<String, List<_Found<T>>> groups,
}) {
  Widget view(BuildContext context) =>
      _FindView<T>(hint: hint, nothing: nothing, groups: groups);
  return context.isPhone
      ? Navigator.of(context, rootNavigator: true).push<T>(
          Fluent2PageRoute(
            fullscreenDialog: true,
            builder: (context) => ColoredBox(
              color: context.colors.neutralBackground2,
              child: ClosesWithEscape(
                close: () => Navigator.maybePop(context),
                fromFields: true,
                child: SafeArea(child: view(context)),
              ),
            ),
          ),
        )
      : showFluent2Dialog<T>(
          context,
          builder: (context) => Align(
            alignment: Alignment.topCenter,
            child: Padding(
              // It opens where the search in the window's bar is.
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      560 *
                      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                  maxHeight: 600,
                ),
                child: _Plate(raised: true, child: view(context)),
              ),
            ),
          ),
        );
}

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
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                _move(1, found.length),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                _move(-1, found.length),
          },
          child: RawEnterToSend(
            controller: words,
            onSend: takeChosen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                spacing: 4,
                children: [
                  if (context.isPhone)
                    context.kit.signButton(
                      context,
                      StudioSign.back,
                      context.words.back,
                      () => Navigator.pop(context),
                    ),
                  Expanded(
                    child: Fluent2SearchBox(
                      controller: words,
                      autofocus: true,
                      hintText: widget.hint,
                      size: _fieldOf(context),
                      onChanged: (_) => setState(() => at = 0),
                      onSubmitted: (_) => takeChosen(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(widget.nothing, style: context.t.body1),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final MapEntry(key: name, value: group)
                          in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: _Heading(name, small: true),
                        ),
                        for (final one in group)
                          _row(one, on: i++ == at && marks, onTap: take),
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
    selected: on,
    leading: ExcludeSemantics(
      child: SizedBox(width: 24, child: Center(child: one.leading)),
    ),
    title: one.label,
    facts: one.facts,
    onPressed: () => onTap(one.value),
  );
}
