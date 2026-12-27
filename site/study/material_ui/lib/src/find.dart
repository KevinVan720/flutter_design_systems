part of '../stint_material.dart';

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

/// Material's search view over [groups], by their names: a phone's fills the
/// screen, a wide window's hangs from its top. It comes back with what was
/// chosen.
Future<T?> _find<T>(
  BuildContext context, {
  required String hint,
  required String nothing,
  required Map<String, List<_Found<T>>> groups,
}) => showDialog<T>(
  context: context,
  builder: (context) {
    final view = _FindView<T>(hint: hint, nothing: nothing, groups: groups);
    return context.isPhone
        ? Dialog.fullscreen(semanticsRole: SemanticsRole.dialog, child: view)
        : Dialog(
            alignment: Alignment.topCenter,
            insetPadding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
            clipBehavior: Clip.antiAlias,
            constraints: BoxConstraints(
              maxWidth:
                  640 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
              maxHeight: 640,
            ),
            child: view,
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
            child: TextField(
              controller: words,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() => at = 0),
              onSubmitted: (_) => takeChosen(),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: widget.hint,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                prefixIcon: context.isPhone
                    ? const BackButton()
                    : const Icon(Icons.search),
                suffixIcon: words.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.words.clear,
                        onPressed: () => setState(() {
                          words.clear();
                          at = 0;
                        }),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: found.isEmpty
              ? Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(widget.nothing, style: context.type.bodyLarge),
                  ),
                )
              : Material(
                  type: MaterialType.transparency,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final MapEntry(key: name, value: group)
                            in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: _Heading(name, small: true),
                          ),
                          for (final one in group)
                            _row(one, on: i++ == at && marks, onTap: take),
                        ],
                      ],
                    ),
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
  }) => ListTile(
    key: on ? chosen : null,
    tileColor: on ? context.colors.onSurface.withValues(alpha: .08) : null,
    leading: ExcludeSemantics(
      child: SizedBox(width: 36, child: Center(child: one.leading)),
    ),
    title: Text(one.label),
    subtitle: one.facts == null ? null : Text(one.facts!),
    onTap: () => onTap(one.value),
  );
}
