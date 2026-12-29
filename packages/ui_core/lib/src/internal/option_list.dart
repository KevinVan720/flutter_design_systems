/// The options list a combobox and a tag input show under their field, the
/// keyboard handling that moves its highlight, and the reveal that keeps the
/// highlighted row in view. Inside ui_core; not exported.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../combobox.dart';
import '../localizations.dart';
import '../pressable.dart';
import 'announce.dart';
import 'back.dart';
import 'focus_visible.dart';
import 'own_place.dart';

/// An option taken from the list, as a [RawAutocomplete]'s `onSelected` gets
/// it: a new object each time, so the autocomplete never skips an option it
/// took before (it compares with the last), and always closes the list.
class RawPick {
  /// A new pick of [option], one object for each time it is taken.
  RawPick(this.option);

  /// The option taken.
  final Object option;
}

/// Keyboard handling for a [RawAutocomplete]'s options list, in place of the
/// autocomplete's own, which clamps at the ends, moves on the key that opens
/// a closed list, and starts on the first option.
///
/// Up and Down move round past the ends; Page Up and Down move four and stop
/// at the ends; Ctrl or Cmd with an arrow goes to the first or the last. All
/// of them pass over a disabled option. On a closed list each opens it
/// without moving, and its highlight starts where the list's `start` says (a
/// combobox's value). Home, End and letters stay with the text.
class RawListKeys {
  _KeyedRows? _list;
  bool _shown = false;
  BuildContext? _field;
  ModalRoute<Object?>? _route;

  /// Whether a list of options is on screen.
  bool get isOpen => _list != null && _shown;

  // Whether an arrow key opened the list that is about to show: its highlight is
  // the keys' from the start.
  bool _openedByKey = false;

  // The views marked as the options under the field ([surface]).
  int _surfaces = 0;
  final ValueNotifier<bool> _opened = ValueNotifier(false);
  bool _publishing = false;
  bool _disposed = false;

  /// Whether the field's options show: the list, or its loading, no-match
  /// or failure view. Told as the frame that shows or hides them ends.
  ValueListenable<bool> get opened => _opened;

  /// Marks [child] as the options shown under the field.
  Widget surface(Widget child) => _Surface(keys: this, child: child);

  void _surfaceShown() {
    _surfaces++;
    _shown = true;
    _syncBack();
    _publish();
  }

  void _surfaceGone() {
    _surfaces--;
    if (_surfaces == 0) _openedByKey = false;
    _syncBack();
    _publish();
  }

  // Shown and hidden in the frame's build: the field hears it after.
  void _publish() {
    if (_disposed) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      _opened.value = _surfaces > 0;
      return;
    }
    if (_publishing) return;
    _publishing = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _publishing = false;
      if (!_disposed) _opened.value = _surfaces > 0;
    });
  }

  /// Releases what this keyboard handling holds, as the field's owner is
  /// disposed.
  void dispose() {
    _disposed = true;
    _opened.dispose();
  }

  /// Wraps the text field so arrows move its highlight and a hardware Enter
  /// accepts it. An active input-method composition keeps its Enter key.
  Widget field(TextEditingController controller, Widget child) => Builder(
    builder: (context) {
      _field = context;
      final route = ModalRoute.of(context);
      if (!identical(route, _route)) {
        _route = route;
        _syncBack();
      }
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: _focusChanged,
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent ||
              (event.logicalKey != LogicalKeyboardKey.enter &&
                  event.logicalKey != LogicalKeyboardKey.numpadEnter) ||
              !controller.value.composing.isCollapsed ||
              HardwareKeyboard.instance.isControlPressed ||
              HardwareKeyboard.instance.isMetaPressed ||
              HardwareKeyboard.instance.isAltPressed ||
              HardwareKeyboard.instance.isShiftPressed) {
            return KeyEventResult.ignored;
          }
          return submit() ? KeyEventResult.handled : KeyEventResult.ignored;
        },
        child: TapRegion(
          groupId: this,
          onTapOutside: _back.pressedBeside,
          child: Actions(actions: _actions, child: child),
        ),
      );
    },
  );

  // The autocomplete opens its list as the field gains focus. Focus given
  // back (a closed popover's or dialog's, ui_core's or Flutter's) is not
  // the user's: the list closes again before it is built, and Down, a press
  // or typing opens it.
  void _focusChanged(bool focused) {
    if (!focused || RawFocusVisible.arrival != RawFocusArrival.restore) {
      return;
    }
    // After the autocomplete has heard the focus too.
    scheduleMicrotask(() {
      final field = _field;
      if (field == null || !field.mounted) return;
      // Its list shows while one of its arrows can move a highlight.
      const shows = AutocompleteNextOptionIntent();
      if (!(_autocomplete(shows)?.isEnabled(shows) ?? false)) return;
      _shown = false;
      _syncBack();
      Actions.maybeInvoke<Intent>(field, const DismissIntent());
    });
  }

  // While the list is open, or what stands in its place (the words that
  // nothing fits, a search under way), the field's route holds this: a system
  // back (Android's button or gesture) closes it as Escape does, focus
  // staying in the field, and the page stays; the next back pops the page.
  late final RawBackHold _back = RawBackHold(() {
    const intent = DismissIntent();
    final field = _field;
    if (!_shown || field == null || !field.mounted) return;
    if (!(_autocomplete(intent)?.isEnabled(intent) ?? false)) return;
    _shown = false;
    _syncBack();
    Actions.maybeInvoke<Intent>(field, intent);
  });

  void _syncBack() =>
      _surfaces > 0 && _shown ? _back.hold(_route) : _back.release();

  /// Takes the highlighted option, and says whether a list was open to take
  /// it from (none is taken when every option is disabled).
  bool submit() {
    final list = _list;
    if (list == null || !_shown) return false;
    list._takeHighlighted();
    return true;
  }

  /// Moves the open list's highlight [by] options, round past the ends: the
  /// arrows of a list that is no autocomplete's.
  void step(int by) => _list?._step(by);

  /// Moves the open list's highlight a page on ([by] 1) or back (-1).
  void page(int by) => _list?._page(by * _pageSize);

  /// Moves the open list's highlight to its [last] option, or its first.
  void edge({required bool last}) => _list?._edge(last: last);

  /// Notes that the list closes: an option was taken.
  void closed() {
    _shown = false;
    _syncBack();
  }

  /// Closes the list the autocomplete shows, from inside it: a search found
  /// nothing to show. Call it only while the list is built (else the
  /// autocomplete passes the dismissal on to the page).
  void hide() {
    final field = _field;
    if (field == null || !field.mounted) return;
    _shown = false;
    _syncBack();
    Actions.maybeInvoke<Intent>(field, const DismissIntent());
  }

  late final Map<Type, Action<Intent>> _actions = {
    AutocompleteNextOptionIntent: _ListKeyAction<AutocompleteNextOptionIntent>(
      this,
      (l) => l._step(1),
    ),
    AutocompletePreviousOptionIntent:
        _ListKeyAction<AutocompletePreviousOptionIntent>(
          this,
          (l) => l._step(-1),
        ),
    AutocompleteFirstOptionIntent:
        _ListKeyAction<AutocompleteFirstOptionIntent>(
          this,
          (l) => l._edge(last: false),
        ),
    AutocompleteLastOptionIntent: _ListKeyAction<AutocompleteLastOptionIntent>(
      this,
      (l) => l._edge(last: true),
    ),
    AutocompleteNextPageOptionIntent:
        _ListKeyAction<AutocompleteNextPageOptionIntent>(
          this,
          (l) => l._page(_pageSize),
        ),
    AutocompletePreviousPageOptionIntent:
        _ListKeyAction<AutocompletePreviousPageOptionIntent>(
          this,
          (l) => l._page(-_pageSize),
        ),
    DismissIntent: _DismissAction(this),
  };

  // RawAutocomplete's page.
  static const int _pageSize = 4;

  // The autocomplete's own action for [intent], under which these keys sit.
  Action<Intent>? _autocomplete(Intent intent) {
    final field = _field;
    if (field == null || !field.mounted) return null;
    return Actions.maybeFind<Intent>(field, intent: intent);
  }

  void _attach(_KeyedRows list) {
    _list = list;
    _openedByKey = false;
    _shown = true;
    _syncBack();
  }

  void _detach(_KeyedRows list) {
    if (identical(_list, list)) _list = null;
    _syncBack();
  }
}

class _Surface extends StatefulWidget {
  const _Surface({required this.keys, required this.child});

  final RawListKeys keys;
  final Widget child;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  @override
  void initState() {
    super.initState();
    widget.keys._surfaceShown();
  }

  @override
  void didUpdateWidget(_Surface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._surfaceGone();
      widget.keys._surfaceShown();
    }
  }

  @override
  void dispose() {
    widget.keys._surfaceGone();
    super.dispose();
  }

  // One region with the field: a press in it is none beside the list.
  @override
  Widget build(BuildContext context) =>
      TapRegion(groupId: widget.keys, child: widget.child);
}

class _ListKeyAction<I extends Intent> extends ContextAction<I> {
  _ListKeyAction(this.keys, this.move);

  final RawListKeys keys;
  final void Function(_KeyedRows list) move;

  // Open: these keys move it. Closed: as the autocomplete's, which opens it
  // when it has options.
  @override
  bool isEnabled(I intent, [BuildContext? context]) =>
      keys.isOpen || (keys._autocomplete(intent)?.isEnabled(intent) ?? false);

  @override
  bool consumesKey(I intent) => isEnabled(intent);

  @override
  Object? invoke(I intent, [BuildContext? context]) {
    final list = keys._list;
    if (list != null && keys._shown) {
      move(list);
      return null;
    }
    // The autocomplete's action opens the list (and moves a highlight of its
    // own, which no list reads); its highlight starts where it should.
    final field = keys._field;
    if (field == null || !field.mounted) return null;
    keys._openedByKey = true;
    // Nothing opened, not even a search's loading view: nothing to tell.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (keys._surfaces == 0) keys._openedByKey = false;
    });
    Actions.maybeInvoke<Intent>(field, intent);
    if (list != null) {
      // Hidden and shown again within a frame: it stayed built.
      keys._shown = true;
      keys._syncBack();
      list._restart();
    }
    return null;
  }
}

// Escape: the autocomplete's, which hides the list (or passes it on when none
// shows); the keys note that the list closes.
class _DismissAction extends ContextAction<DismissIntent> {
  _DismissAction(this.keys);

  final RawListKeys keys;

  @override
  bool isEnabled(DismissIntent intent, [BuildContext? context]) =>
      keys._autocomplete(intent)?.isEnabled(intent) ?? false;

  @override
  Object? invoke(DismissIntent intent, [BuildContext? context]) {
    keys._shown = false;
    keys._syncBack();
    final field = keys._field;
    return field == null || !field.mounted
        ? null
        : Actions.maybeInvoke<Intent>(field, intent);
  }
}

/// A scrolling list of options with a keyboard highlight: what a combobox
/// and a tag input show under their field, as a [RawAutocomplete]'s options
/// view. [keys] move the highlight; the item under it scrolls into view and
/// is announced.
class RawOptionList<T extends Object> extends StatefulWidget {
  /// A list of [options]; a tap or Enter on an enabled one calls
  /// [onSelected].
  const RawOptionList({
    super.key,
    required this.keys,
    required this.options,
    required this.start,
    required this.onSelected,
    required this.value,
    required this.isOptionEnabled,
    required this.highlightFollowsPointer,
    required this.focusedByKeysOnly,
    this.opensHighlighted = false,
    required this.displayStringForOption,
    required this.optionBuilder,
    required this.surfaceBuilder,
    required this.maxHeight,
    required this.padding,
    required this.semanticLabel,
  });

  /// The keyboard handling that moves the highlight and takes the
  /// highlighted option.
  final RawListKeys keys;

  /// The options shown.
  final List<T> options;

  /// Where the highlight starts, when the list opens and when its options
  /// change: an index into [options], or -1 for none.
  final int start;

  /// Takes an option.
  final ValueChanged<T> onSelected;

  /// The option already taken, shown as [WidgetState.selected].
  final T? value;

  /// Whether an option can be taken; null: all can.
  final bool Function(T option)? isOptionEnabled;

  /// Whether a pointer moving over an option that can be taken highlights
  /// it: one place for the pointer and the keyboard, no option
  /// [WidgetState.hovered].
  final bool highlightFollowsPointer;

  /// Whether an option is [WidgetState.focused] only where a key moved the
  /// highlight, as [RawCombobox.focusedByKeysOnly].
  final bool focusedByKeysOnly;

  /// Whether a list that opens on its chosen option shows it as hovered too, with
  /// [focusedByKeysOnly].
  final bool opensHighlighted;

  /// An option's text, for the announcement.
  final String Function(T option) displayStringForOption;

  /// Paints one option.
  final RawOptionBuilder<T> optionBuilder;

  /// Paints the surface around the list.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  /// The list's greatest height, [padding] counted in.
  final double maxHeight;

  /// The room round the options, inside what scrolls.
  final EdgeInsetsGeometry padding;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  @override
  State<RawOptionList<T>> createState() => _OptionListState<T>();
}

// What the keys move through: a list's options, or a failed search's one
// row ("Try again").
abstract class _KeyedRows {
  void _step(int by);
  void _edge({required bool last});
  void _page(int by);
  void _takeHighlighted();
  void _restart();
}

// What put the highlight where it is.
enum _HighlightedBy { opening, typing, pointer, key }

class _OptionListState<T extends Object> extends State<RawOptionList<T>>
    implements _KeyedRows {
  late int _highlighted = widget.start;
  _HighlightedBy _by = _HighlightedBy.opening;
  int? _announced;

  final RawRowReveal _reveal = RawRowReveal();
  // The row last brought into view for the highlight.
  late int _shownRow = _highlighted;

  @override
  void initState() {
    super.initState();
    if (widget.keys._openedByKey) _by = _HighlightedBy.key;
    widget.keys._attach(this);
    // Opened: the chosen option in view, else the highlighted one.
    final value = widget.value;
    final chosen = value == null ? -1 : widget.options.indexOf(value);
    _reveal.reveal(chosen >= 0 ? chosen : _highlighted);
  }

  @override
  void didUpdateWidget(RawOptionList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._detach(this);
      widget.keys._attach(this);
    }
    if (!_same(oldWidget)) {
      _highlighted = widget.start;
      _by = _HighlightedBy.typing;
      _reveal.forget();
    }
  }

  @override
  void dispose() {
    widget.keys._detach(this);
    _reveal.dispose();
    super.dispose();
  }

  // Whether the options are those of [old]: the same ones, or a page's own built
  // anew, which say the same.
  bool _same(RawOptionList<T> old) {
    if (identical(old.options, widget.options)) return true;
    if (old.options.length != _count) return false;
    for (final (i, before) in old.options.indexed) {
      final now = widget.options[i];
      if (before != now &&
          old.displayStringForOption(before) !=
              widget.displayStringForOption(now)) {
        return false;
      }
    }
    return true;
  }

  int get _count => widget.options.length;

  bool _enabled(int i) =>
      widget.isOptionEnabled?.call(widget.options[i]) ?? true;

  void _moveTo(int index, [_HighlightedBy by = _HighlightedBy.key]) {
    if (index == _highlighted && by == _by) return;
    setState(() {
      _highlighted = index;
      _by = by;
    });
  }

  @override
  void _restart() {
    widget.keys._openedByKey = false;
    _moveTo(widget.start);
  }

  // The highlighted [option]'s state.
  WidgetState? _lit(T option) => switch (_by) {
    _ when !widget.focusedByKeysOnly => WidgetState.focused,
    _HighlightedBy.key => WidgetState.focused,
    // It is selected, and that says it.
    _HighlightedBy.opening
        when option == widget.value && !widget.opensHighlighted =>
      null,
    _ => WidgetState.hovered,
  };

  // Up and Down: the next enabled option that way, round past the ends.
  @override
  void _step(int by) {
    var i = _highlighted;
    for (var k = 0; k < _count; k++) {
      i = i < 0 || i >= _count ? (by > 0 ? 0 : _count - 1) : (i + by) % _count;
      if (_enabled(i)) return _moveTo(i);
    }
  }

  // Ctrl or Cmd with an arrow: the first or the last enabled option.
  @override
  void _edge({required bool last}) {
    for (var k = 0; k < _count; k++) {
      final i = last ? _count - 1 - k : k;
      if (_enabled(i)) return _moveTo(i);
    }
  }

  // Page Up and Down: [by] options on, stopping at the ends, onto the
  // nearest enabled option (on past it, else back).
  @override
  void _page(int by) {
    if (_count == 0) return;
    final to = (_highlighted < 0 ? 0 : _highlighted + by).clamp(0, _count - 1);
    final on = by > 0 ? 1 : -1;
    for (var i = to; i >= 0 && i < _count; i += on) {
      if (_enabled(i)) return _moveTo(i);
    }
    for (var i = to - on; i >= 0 && i < _count; i -= on) {
      if (_enabled(i)) return _moveTo(i);
    }
  }

  @override
  void _takeHighlighted() {
    final i = _highlighted;
    if (i >= 0 && i < _count && _enabled(i)) {
      widget.onSelected(widget.options[i]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = _highlighted < _count ? _highlighted : -1;
    if (_announced != highlighted && highlighted >= 0 && _announced != null) {
      final message = widget.displayStringForOption(
        widget.options[highlighted],
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) rawAnnounce(context, message);
      });
    }
    _announced = highlighted;
    // Every move of the highlight keeps its row in view.
    if (highlighted != _shownRow) {
      _shownRow = highlighted;
      _reveal.reveal(highlighted);
    }
    final list = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: ListView.builder(
        controller: _reveal.controller,
        padding: _reveal.room = widget.padding.resolve(
          Directionality.of(context),
        ),
        shrinkWrap: true,
        itemCount: _count,
        itemBuilder: (context, index) {
          final option = widget.options[index];
          final lit = index == highlighted;
          final enabled = _enabled(index);
          final follows = widget.highlightFollowsPointer;
          Widget item = RawButton(
            onPressed: enabled ? () => widget.onSelected(option) : null,
            // A finger's press takes the highlight, as a mouse's hover has.
            onStatesChanged: follows
                ? (states) {
                    if (states.contains(WidgetState.pressed)) {
                      _moveTo(index, _HighlightedBy.pointer);
                    }
                  }
                : null,
            selected: option == widget.value,
            semanticSelected: option == widget.value,
            builder: (context, states, _) =>
                widget.optionBuilder(context, option, {
                  ...follows
                      ? states.difference(const {WidgetState.hovered})
                      : states,
                  if (lit) ?_lit(option),
                }),
          );
          // The pointer's moves, not a row scrolled under a resting
          // pointer (the keys scroll the list), move the highlight; leaving
          // the list leaves it where it is.
          if (follows && enabled) {
            item = MouseRegion(
              // Not a finger's hover: the web sends one as a finger lifts, and no
              // exit follows it.
              onHover: (event) {
                if (event.kind != PointerDeviceKind.touch) {
                  _moveTo(index, _HighlightedBy.pointer);
                }
              },
              child: item,
            );
          }
          return _reveal.row(index, item);
        },
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: widget.surfaceBuilder?.call(context, list) ?? list,
    );
  }
}

/// Keeps a lazy list's highlighted row fully in view: the list scrolls by
/// [controller], each row is laid out through [row], and [reveal] brings a
/// row into view whether it is built or not. A lazy list builds no row past
/// its viewport and cache, so a row cannot reveal itself: an unbuilt row is
/// first scrolled to where the rows measured so far put it, then shown
/// exactly once it is built, with the list's padding ([room]) round it. Only
/// the list moves, not the scrollables around it (a command palette on a
/// page).
class RawRowReveal {
  /// Reveals the rows of a list. One that [keepsPlace] has a [PageStorageKey] of
  /// its own and opens where it was left.
  RawRowReveal({bool keepsPlace = false})
    : controller = keepsPlace
          ? OwnPlaceController()
          : ScrollController(keepScrollOffset: false);

  /// The controller the list scrolls by. It opens at the top, unless it keeps its
  /// place, and is brought to its highlighted row; the place a list round it
  /// remembers is not its own.
  final ScrollController controller;

  /// The list's padding, which shows round the row that is revealed: a row's
  /// ring may be drawn there.
  EdgeInsets room = EdgeInsets.zero;

  final Map<int, _RevealRowState> _rows = {};
  final Map<int, double> _extents = {};
  int _ticket = 0;

  /// Releases [controller].
  void dispose() => controller.dispose();

  /// The list's row at [index], laid out as [child].
  Widget row(int index, Widget child) =>
      _RevealRow(reveal: this, index: index, child: child);

  /// Forgets the rows' heights: the list's rows changed.
  void forget() => _extents.clear();

  /// Brings row [index] fully into view after this frame; a later call
  /// takes over.
  void reveal(int index) {
    if (index < 0) return;
    final ticket = ++_ticket;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _bring(index, ticket, 8))
      ..ensureVisualUpdate();
  }

  void _bring(int index, int ticket, int tries) {
    if (ticket != _ticket || !controller.hasClients) return;
    final position = controller.position;
    for (final MapEntry(:key, :value) in _rows.entries) {
      final box = value.context.findRenderObject();
      if (box is RenderBox && box.hasSize) _extents[key] = box.size.height;
    }
    final row = _rows[index]?.context.findRenderObject();
    if (row is RenderBox && row.attached && row.hasSize) {
      final viewport = RenderAbstractViewport.of(row);
      final rect = room.inflateRect(Offset.zero & row.size);
      double at(double alignment) =>
          viewport.getOffsetToReveal(row, alignment, rect: rect).offset;
      // No further than the row needs; one taller than the list shows its top.
      final to = math
          .min(math.max(position.pixels, at(1)), at(0))
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (to != position.pixels) position.jumpTo(to);
      return;
    }
    if (tries == 0) return;
    final to = _offsetOf(index)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (to != position.pixels) position.jumpTo(to);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _bring(index, ticket, tries - 1))
      ..ensureVisualUpdate();
  }

  // Where row [index] starts: the rows before it, at their measured heights,
  // the rows not yet built at the mean of those measured.
  double _offsetOf(int index) {
    final mean = _extents.isEmpty
        ? 0.0
        : _extents.values.reduce((a, b) => a + b) / _extents.length;
    var offset = room.top;
    for (var i = 0; i < index; i++) {
      offset += _extents[i] ?? mean;
    }
    return offset;
  }
}

class _RevealRow extends StatefulWidget {
  const _RevealRow({
    required this.reveal,
    required this.index,
    required this.child,
  });

  final RawRowReveal reveal;
  final int index;
  final Widget child;

  @override
  State<_RevealRow> createState() => _RevealRowState();
}

class _RevealRowState extends State<_RevealRow> {
  @override
  void initState() {
    super.initState();
    widget.reveal._rows[widget.index] = this;
  }

  @override
  void didUpdateWidget(_RevealRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        !identical(oldWidget.reveal, widget.reveal)) {
      _leave(oldWidget);
      widget.reveal._rows[widget.index] = this;
    }
  }

  @override
  void dispose() {
    _leave(widget);
    super.dispose();
  }

  void _leave(_RevealRow row) {
    if (identical(row.reveal._rows[row.index], this)) {
      row.reveal._rows.remove(row.index);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// A search's states (debounced, loading, failed).

/// A search as a combobox or a tag input runs it: after its debounce, the
/// latest query's result only (an earlier one that arrives late is
/// dropped), and a failure kept for the list to show.
class RawSearchRun<T extends Object> extends ChangeNotifier {
  String _query = '';
  bool _loading = false;
  List<T> _found = const [];
  Object? _error;
  StackTrace? _stackTrace;
  int _ticket = 0;
  int _retries = 0;
  Timer? _wait;
  Completer<void>? _waiting;
  RawOptionSearch<T>? _search;
  bool _dropped = false;
  bool _disposed = false;
  // The latest search, for the same words asked for again.
  Future<List<T>?>? _latest;

  /// The text of the latest search.
  String get query => _query;

  /// Whether the latest search is pending (waiting out its debounce, or
  /// searching).
  bool get loading => _loading;

  /// What the last search that finished found; kept while the next loads.
  List<T> get found => _found;

  /// What the latest search threw, if it failed.
  Object? get error => _error;

  /// Where it threw.
  StackTrace? get stackTrace => _stackTrace;

  /// How many times [retry] ran a search again.
  int get retries => _retries;

  /// Whether a search the list's closing dropped ([drop]) waits to run again
  /// as it opens ([resume]).
  bool get dropped => _dropped;

  /// Searches [query] with [search], after [debounce] when it is given; a
  /// later run, or [drop], drops this one. What it found, or null when it
  /// was dropped or failed (then [error]; with [report] also
  /// [FlutterError.reportError]).
  ///
  /// The words of the latest search again, while it is under way or once it
  /// has found: that search. The caret moved in them, or an input method ended
  /// a word.
  Future<List<T>?> run(
    String query,
    RawOptionSearch<T> search, {
    Duration? debounce,
    bool report = false,
  }) {
    final latest = _latest;
    if (latest != null && query == _query && !_dropped && _error == null) {
      return latest;
    }
    return _latest = _start(query, search, debounce: debounce, report: report);
  }

  Future<List<T>?> _start(
    String query,
    RawOptionSearch<T> search, {
    Duration? debounce,
    bool report = false,
  }) async {
    final ticket = ++_ticket;
    _search = search;
    _dropped = false;
    _cancelWait();
    _query = query;
    _loading = true;
    _error = null;
    _stackTrace = null;
    _notify();
    if (debounce != null && debounce > Duration.zero) {
      final waiting = _waiting = Completer<void>();
      _wait = Timer(debounce, () {
        if (!waiting.isCompleted) waiting.complete();
      });
      await waiting.future;
      if (ticket != _ticket) return null;
    }
    try {
      final found = (await search(query)).toList();
      if (ticket != _ticket) return null;
      _found = found;
      _loading = false;
      _notify();
      return found;
    } catch (error, stackTrace) {
      if (ticket != _ticket) return null;
      _error = error;
      _stackTrace = stackTrace;
      _loading = false;
      _notify();
      if (report) _report(error, stackTrace);
      return null;
    }
  }

  /// Runs the latest search again for the same text, at once.
  void retry() {
    final search = _search;
    if (search == null || _disposed) return;
    _retries++;
    _latest = null;
    unawaited(run(_query, search));
  }

  /// Drops a pending search: the list closed. Nothing is said.
  void drop() {
    _ticket++;
    _cancelWait();
    if (_loading) _dropped = true;
    _loading = false;
  }

  /// Runs a search [drop] dropped again: the list opened again on the same
  /// text.
  void resume() {
    final search = _search;
    if (!_dropped || search == null || _disposed) return;
    unawaited(run(_query, search));
  }

  void _cancelWait() {
    _wait?.cancel();
    _wait = null;
    final waiting = _waiting;
    _waiting = null;
    // A dropped wait ends, so its run returns.
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    drop();
    super.dispose();
  }
}

/// Reports a search's failure where Flutter reports errors: a list with no
/// way to show it closes.
void _report(Object error, StackTrace stackTrace) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: error,
    stack: stackTrace,
    library: 'ui_core',
    context: ErrorDescription('while searching for options'),
  ),
);

/// The list's surface while a search is pending: [builder]'s painting, read
/// as [RawWidgetsLocalizations.loadingLabel], as it appears.
Widget rawSearchLoading(
  BuildContext context,
  WidgetBuilder builder,
  RawOptionsSurfaceBuilder? surfaceBuilder,
) {
  final painted = builder(context);
  return Semantics(
    container: true,
    liveRegion: true,
    label: RawWidgetsLocalizations.of(context).loadingLabel,
    child: ExcludeSemantics(
      child: surfaceBuilder?.call(context, painted) ?? painted,
    ),
  );
}

/// The list's surface after a search failed: the design system's [builder]
/// with a way to try again, which the keyboard reaches as the list's one row
/// (Down moves there, Enter runs [retry]); a screen reader hears
/// [RawWidgetsLocalizations.searchFailedMessage] as it appears, and the focus
/// stays in the field.
class RawSearchFailure extends StatefulWidget {
  /// A failure of [error], with [retry].
  const RawSearchFailure({
    super.key,
    required this.keys,
    required this.error,
    required this.stackTrace,
    required this.retry,
    required this.builder,
    required this.surfaceBuilder,
  });

  /// The keyboard handling that reaches "Try again".
  final RawListKeys keys;

  /// What the search threw.
  final Object error;

  /// Where it threw.
  final StackTrace? stackTrace;

  /// Runs the search again.
  final VoidCallback retry;

  /// Paints the failure.
  final RawSearchErrorBuilder builder;

  /// Paints the list's surface around it.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  @override
  State<RawSearchFailure> createState() => _SearchFailureState();
}

class _SearchFailureState extends State<RawSearchFailure>
    implements _KeyedRows {
  bool _lit = false;

  @override
  void initState() {
    super.initState();
    widget.keys._attach(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        rawAnnounce(
          context,
          RawWidgetsLocalizations.of(context).searchFailedMessage,
          ownRegion: true,
        );
      }
    });
  }

  @override
  void didUpdateWidget(RawSearchFailure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._detach(this);
      widget.keys._attach(this);
    }
    if (!identical(oldWidget.error, widget.error)) _lit = false;
  }

  @override
  void dispose() {
    widget.keys._detach(this);
    super.dispose();
  }

  // One row: every move lights it.
  void _light() {
    if (_lit) return;
    setState(() => _lit = true);
    rawAnnounce(context, RawWidgetsLocalizations.of(context).retryButtonLabel);
  }

  @override
  void _step(int by) => _light();

  @override
  void _edge({required bool last}) => _light();

  @override
  void _page(int by) => _light();

  @override
  void _restart() {
    if (_lit) setState(() => _lit = false);
  }

  @override
  void _takeHighlighted() {
    if (_lit) widget.retry();
  }

  @override
  Widget build(BuildContext context) {
    final painted = widget.builder(
      context,
      RawSearchError(
        error: widget.error,
        stackTrace: widget.stackTrace,
        retry: widget.retry,
        focused: _lit,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: RawWidgetsLocalizations.of(context).searchFailedMessage,
      child: widget.surfaceBuilder?.call(context, painted) ?? painted,
    );
  }
}

/// Keeps a live list's search while it shows, and drops a pending one when
/// it closes.
class RawSearchScope extends StatefulWidget {
  /// Keeps [run] for the list [child] while it shows.
  const RawSearchScope({super.key, required this.run, required this.child});

  /// The list's search, kept while the list shows.
  final RawSearchRun<Object> run;

  /// The list whose search this keeps.
  final Widget child;

  @override
  State<RawSearchScope> createState() => _SearchScopeState();
}

class _SearchScopeState extends State<RawSearchScope> {
  @override
  void initState() {
    super.initState();
    // After the frame that builds the list: a search notifies as it starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.run.resume();
    });
  }

  @override
  void dispose() {
    widget.run.drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
