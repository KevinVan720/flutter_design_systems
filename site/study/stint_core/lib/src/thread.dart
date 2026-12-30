import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, rawReduceMotionOf;

import 'controller.dart';
import 'models.dart';

/// A task's comments, oldest first, each in the look's own [bubble] and the
/// first of a day under its [day] line. Opened, it starts at its first day's
/// line and leaves the page where it stands (the page above it may hold the
/// tabs that opened it); one that joins the end is brought into view. As a
/// phone's keyboard comes and goes, what stood over the field stays over it.
class TaskThread extends StatefulWidget {
  const TaskThread({
    super.key,
    required this.model,
    required this.task,
    required this.day,
    required this.bubble,
    this.gaps = (run: 4, turn: 12, day: 20),
  });

  final StintController model;

  /// The task's id.
  final String task;

  /// The line over a day's first comment.
  final Widget Function(BuildContext context, String name) day;

  final Widget Function(BuildContext context, ThreadComment comment) bubble;

  /// Between comments of one run, before another teammate's, and before a
  /// day's line.
  final ({double run, double turn, double day}) gaps;

  @override
  State<TaskThread> createState() => _TaskThreadState();
}

class _TaskThreadState extends State<TaskThread> with WidgetsBindingObserver {
  final _latest = GlobalKey();

  /// How far the keyboard had come up when it was last heard of.
  double _keyboard = 0;

  /// The comments shown so far; counted as the thread opens, so the first
  /// that joins is seen to join.
  late int _count;

  List<ThreadComment> get _thread => widget.model.thread(widget.task);

  @override
  void initState() {
    super.initState();
    _count = _thread.length;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final keyboard = View.of(context).viewInsets.bottom, was = _keyboard;
    _keyboard = keyboard;
    final page = Scrollable.maybeOf(context)?.position;
    if (page == null || !page.hasContentDimensions) return;
    if (was == 0 && keyboard > 0) {
      _keep(page, page.pixels, page.maxScrollExtent - page.pixels);
    }
  }

  /// Keeps what stood over the field over it with each frame, as the page makes
  /// room for the keyboard in steps and the field grows, until the keyboard has
  /// gone: [under] is how much of the page was hidden there when it was [at].
  void _keep(ScrollPosition page, double at, double under) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !page.hasContentDimensions) return;
        final end = page.maxScrollExtent;
        // The reader scrolled.
        if ((page.pixels - at).abs() > .5) under = end - page.pixels;
        final to = math.max(page.minScrollExtent, end - under);
        if ((page.pixels - to).abs() > .5) page.jumpTo(to);
        if (_keyboard > 0) _keep(page, page.pixels, under);
      });

  @override
  void didUpdateWidget(TaskThread old) {
    super.didUpdateWidget(old);
    final joined = old.task == widget.task && _thread.length > _count;
    _count = _thread.length;
    if (!joined) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_latest.currentContext case final comment?) {
        Scrollable.ensureVisible(
          comment,
          alignment: 1,
          duration: rawReduceMotionOf(comment)
              ? Duration.zero
              : const Duration(milliseconds: 240),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.model, gaps = widget.gaps, thread = _thread;
    final now = c.repository.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in thread.indexed) ...[
          if (item.opensDay)
            Padding(
              padding: EdgeInsets.only(
                top: i == 0 ? 0 : gaps.day,
                bottom: gaps.turn,
              ),
              child: widget.day(
                context,
                c.words.commentDay(item.comment.at, now),
              ),
            )
          else
            SizedBox(
              height: switch (item.position) {
                RawChatRunPosition.first ||
                RawChatRunPosition.single => gaps.turn,
                _ => gaps.run,
              },
            ),
          KeyedSubtree(
            key: i == thread.length - 1 ? _latest : null,
            child: widget.bubble(context, item),
          ),
        ],
      ],
    );
  }
}

/// A comment being written: [builder] lays out the look's own field and its
/// Send key, whose callback is null while there is nothing to send. Enter
/// sends and Shift+Enter starts a line; what was sent leaves the field, which
/// keeps the focus. The Return of a phone's keyboard on the screen starts a
/// line.
class CommentField extends StatefulWidget {
  const CommentField({
    super.key,
    this.controller,
    this.busy = false,
    required this.onSend,
    required this.builder,
  });

  /// The words, where they outlive the field; it keeps its own when null.
  final TextEditingController? controller;

  /// Whether the last one is still being answered: Enter then waits, and the
  /// words stay.
  final bool busy;
  final ValueChanged<String> onSend;
  final Widget Function(
    BuildContext context,
    TextEditingController text,
    VoidCallback? send,
  )
  builder;

  @override
  State<CommentField> createState() => _CommentFieldState();
}

class _CommentFieldState extends State<CommentField> {
  TextEditingController? _own;
  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _send() {
    final comment = _text.text.trim();
    _text.clear();
    widget.onSend(comment);
  }

  // A browser on a phone tells of the Return on its screen as of a key's.
  static bool get _onScreen =>
      kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    final enter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    // Enter also ends a word being composed, as Chinese is typed: that one
    // stays with the input method.
    if (!enter ||
        event is KeyUpEvent ||
        _onScreen ||
        HardwareKeyboard.instance.isShiftPressed ||
        _text.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && !widget.busy && _text.text.trim().isNotEmpty) {
      _send();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _onKey,
    child: ValueListenableBuilder(
      valueListenable: _text,
      builder: (context, value, _) => widget.builder(
        context,
        _text,
        value.text.trim().isEmpty ? null : _send,
      ),
    ),
  );
}
