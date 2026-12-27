import 'dart:math' show max, min;

import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'assistant.dart';
import 'assistant_words.dart';
import 'controller.dart';
import 'fit.dart';
import 'thread.dart';
import 'words.dart';

/// What the Assistant page asks of a look: the look's own parts, and nothing
/// drawn for the page.
abstract class AssistantKit {
  const AssistantKit();

  /// The words of an answer, quiet words, and a card's title.
  TextStyle body(BuildContext context);
  TextStyle quiet(BuildContext context);
  TextStyle strong(BuildContext context);

  /// The greeting of an empty talk.
  TextStyle greeting(BuildContext context) => strong(context);

  /// Between two rows of the talk, between the parts of one, and between a
  /// mark and its words.
  double get gap => 24;
  double get small => 12;
  double get beside => 10;

  /// Above and below a line of work, as far as [fold] leaves none itself.
  double get aroundWork => 12;

  /// How far [quietButton]'s words stand in from its side: under an answer
  /// they stand on the text's edge.
  double get quietInset => 0;

  // The small parts.
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  });
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  });

  /// A mark, silent when [label] is empty.
  Widget mark(RawWorkState state, {String? label});
  Widget count(int value, String Function(num value) format, TextStyle style);
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  });

  /// The talk: it follows its end, but no further than [question] stays in
  /// view, so that a long answer is read from its start. The way to the newest
  /// message stands [wayAt] in the margins [wayIn].
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required EdgeInsetsDirectional wayIn,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  });

  /// A change to a text, line by line.
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines);
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  });
  Widget recording(StintWords w, double level);

  // The parts the look has.
  /// What the person said, on their side; [voice] plays it back.
  Widget said(BuildContext context, String text, {Widget? voice});

  /// Work, folded: [title] after its [mark], the steps in [child].
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  });
  Widget card(BuildContext context, Widget child);

  /// The bars of a card, each with its label under it.
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars);

  /// A figure of a card: what it counts, and its value.
  Widget figure(BuildContext context, String label, Widget value);

  /// The style of a card's figures.
  TextStyle figureStyle(BuildContext context);

  /// The space round a row of a card, and the line between two.
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  });
  Widget button(String label, VoidCallback onPressed, {bool main = false});

  /// A small act under an answer or beside a line, in words.
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  });

  /// One of the four things to pick. [large] in the empty talk.
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  });
  Widget remove(String label, VoidCallback onPressed);
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  });

  /// The glyph of Copy, and of Copied.
  Widget copyIcon({required bool copied});

  /// Where the words will stand.
  Widget waiting();

  /// The field. It sends, stops while [busy], and speaks while it is empty.
  /// It is built again as its text changes.
  Widget field(
    BuildContext context,
    StintWords w, {
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool busy,
    required ValueChanged<String> onSend,
    required VoidCallback onStop,
    required VoidCallback onVoice,
  });

  /// The field's place while a message is spoken: [bars] and [length] between
  /// a button that drops the message and one that sends it.
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  });

  /// The talk over the field.
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      field,
    ],
  );

  /// What the talk leaves free round it inside [frame].
  EdgeInsets talkPadding(BuildContext context) =>
      const EdgeInsets.symmetric(vertical: 24);
}

/// Keeps [child] above a phone's keyboard, in a page that ends above what
/// stands along the window's foot.
class AboveKeyboard extends StatelessWidget {
  const AboveKeyboard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _InPage(
    builder: (context, keyboard) {
      final media = MediaQuery.of(context), clear = media.padding;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        // What a page keeps clear along its foot, for a dock over it, is under
        // the keyboard then.
        child: MediaQuery(
          data: media.copyWith(
            padding: clear.copyWith(bottom: max(0, clear.bottom - keyboard)),
          ),
          child: child,
        ),
      );
    },
  );
}

/// A page that lifts itself over a phone's keyboard, and stands above what runs
/// along the window's foot: told only how far the keyboard reaches into it.
class KeyboardInPage extends StatelessWidget {
  const KeyboardInPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _InPage(
    builder: (context, keyboard) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          viewInsets: media.viewInsets.copyWith(bottom: keyboard),
        ),
        child: child,
      );
    },
  );
}

// Tells [builder] how far a phone's keyboard reaches into the page. Where the
// page ends is seen once it is laid out: a look may have a bar over it, too.
class _InPage extends StatefulWidget {
  const _InPage({required this.builder});

  final Widget Function(BuildContext context, double keyboard) builder;

  @override
  State<_InPage> createState() => _InPageState();
}

class _InPageState extends State<_InPage> {
  double _window = 0;
  double? _foot;

  void _measure(Duration _) {
    if (!mounted) return;
    final page = context.findRenderObject();
    if (page is! RenderBox || !page.hasSize) return;
    final end = page.localToGlobal(Offset(0, page.size.height)).dy;
    final foot = max(0.0, _window - end);
    if ((foot - (_foot ?? -1)).abs() > .5) setState(() => _foot = foot);
  }

  // The window's keyboard: a shell tells the page less of it, as much as
  // reaches past its bar.
  @override
  Widget build(BuildContext context) => WithKeyboard(
    builder: (context, keyboard) => LayoutBuilder(
      builder: (context, page) {
        _window = MediaQuery.sizeOf(context).height;
        WidgetsBinding.instance.addPostFrameCallback(_measure);
        final foot = _foot ?? _window - page.maxHeight;
        return widget.builder(context, max(0, keyboard - foot));
      },
    ),
  );
}

/// Tells [builder] how far a phone's keyboard reaches into the window, also in
/// a page that something above it has lifted over the keyboard already.
class WithKeyboard extends StatelessWidget {
  const WithKeyboard({super.key, required this.builder});

  final Widget Function(BuildContext context, double keyboard) builder;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (window) {
          final keyboard = MediaQuery.viewInsetsOf(window).bottom;
          return MediaQuery(
            data: data,
            child: Builder(builder: (context) => builder(context, keyboard)),
          );
        },
      ),
    );
  }
}

/// A line along the top of [talk] once some of it has gone up past the edge,
/// for a page whose title draws no line of its own there.
class TalkRule extends StatefulWidget {
  const TalkRule({super.key, required this.color, required this.talk});

  final Color color;
  final Widget talk;

  @override
  State<TalkRule> createState() => _TalkRuleState();
}

class _TalkRuleState extends State<TalkRule> {
  bool _under = false;

  bool _saw(ScrollMetrics metrics) {
    final under = metrics.axis == Axis.vertical && metrics.extentBefore > 0;
    if (metrics.axis == Axis.vertical && under != _under) {
      setState(() => _under = under);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _saw(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _saw(note.metrics),
          child: widget.talk,
        ),
      ),
      if (_under)
        Positioned(
          left: 0,
          top: 0,
          right: 0,
          height: 1,
          child: IgnorePointer(child: ColoredBox(color: widget.color)),
        ),
    ],
  );
}

/// The Assistant page under its bar: the talk, the four things to pick, and
/// the field. One column, [maxWidth] at most.
class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.model, required this.kit});

  final StintController model;
  final AssistantKit kit;

  /// How wide the column gets.
  static const double maxWidth = 760;

  /// Whether the window is a phone's.
  static bool onPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  /// Where the way to the newest message stands over a talk [width] wide with
  /// [talk] free round it, and in what margins: past the column's end, where it
  /// covers no word, or at the column's own end where there is no room for it
  /// beside the column.
  static ({AlignmentGeometry at, EdgeInsetsDirectional within}) wayOver(
    BuildContext context,
    double width,
    EdgeInsets talk,
  ) {
    const gap = 12.0;
    final (start, end) = Directionality.of(context) == TextDirection.rtl
        ? (talk.right, talk.left)
        : (talk.left, talk.right);
    final room = width - start - end;
    final beside = start + (room + min(room, maxWidth)) / 2 + gap;
    // The way with a count in it.
    final way = MediaQuery.textScalerOf(context).scale(120);
    return beside + way + gap <= width
        ? (
            at: AlignmentDirectional.bottomStart,
            within: EdgeInsetsDirectional.only(start: beside),
          )
        : (
            at: AlignmentDirectional.bottomEnd,
            within: EdgeInsetsDirectional.only(start: start, end: end),
          );
  }

  /// [child] in the page's column, in the middle of its width.
  static Widget column(
    Widget child, {
    AlignmentGeometry alignment = Alignment.topCenter,
  }) => Align(
    alignment: alignment,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _scroll = ScrollController();
  final _field = FocusNode(debugLabel: 'Assistant field');
  // The words take the focus as they are selected, not on Tab's way.
  final _words = FocusNode(debugLabel: 'Assistant talk', skipTraversal: true);
  bool _following = true;
  int _seen = 0;

  AssistantKit get kit => widget.kit;
  StintAssistant get talk => widget.model.assistant;
  StintWords get w => widget.model.words;

  @override
  void initState() {
    super.initState();
    talk.announce = _announce;
    _wasEmpty = talk.entries.isEmpty;
    talk.addListener(_emptied);
  }

  // A new chat takes the button that began it away: a keyboard goes on in
  // the field. The old talk is gone at once, for the greeting to come alone.
  late bool _wasEmpty;
  int _chat = 0;
  void _emptied() {
    final empty = talk.entries.isEmpty;
    if (empty && !_wasEmpty) {
      _chat++;
      _toField();
    }
    _wasEmpty = empty;
  }

  // A finger is left alone: a field in focus brings up its keyboard.
  void _toField() {
    if (FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      _field.requestFocus();
    }
  }

  @override
  void dispose() {
    talk.removeListener(_emptied);
    if (talk.announce == _announce) talk.announce = null;
    _scroll.dispose();
    _field.dispose();
    _words.dispose();
    super.dispose();
  }

  void _announce(String words) {
    if (!mounted || !MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      words,
      Directionality.of(context),
    );
  }

  void _pick(AssistantThing thing) {
    // The picked button goes, too.
    _toField();
    talk.pick(thing);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: talk,
    builder: (context, _) => kit.frame(
      context,
      talk: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final way = AssistantPage.wayOver(
                context,
                box.maxWidth,
                kit.talkPadding(context),
              );
              return kit.follow(
                w,
                question: switch (talk.entries
                    .whereType<AssistantSaid>()
                    .lastOrNull) {
                  null => null,
                  final last => GlobalObjectKey(last),
                },
                wayAt: way.at,
                wayIn: way.within,
                controller: _scroll,
                newCount: _following ? 0 : talk.entries.length - _seen,
                onFollowing: (now) => setState(() {
                  _following = now;
                  _seen = talk.entries.length;
                }),
                child: _talk(context),
              );
            },
          ),
          _greeting(context),
        ],
      ),
      field: _foot(context),
    ),
  );

  Widget _talk(BuildContext context) => FocusTraversalGroup(
    policy: _PastTheBrowsersMenu(),
    child: SelectableRegion(
      focusNode: _words,
      selectionControls: emptyTextSelectionControls,
      child: SingleChildScrollView(
        // Each chat has a list of its own: a browser keeps how far a list had
        // been scrolled, and a screen reader would find the next chat's
        // buttons that far below where they stand.
        key: ValueKey(_chat),
        controller: _scroll,
        padding: kit.talkPadding(context),
        child: AssistantPage.column(_said(context)),
      ),
    ),
  );

  // Over the talk, in the middle of the room there is, and clears as the talk
  // begins. Where it is higher than that it starts at its top, and scrolls.
  Widget _greeting(BuildContext context) => IgnorePointer(
    ignoring: talk.entries.isNotEmpty,
    child: LayoutBuilder(
      builder: (context, box) {
        final padding = kit.talkPadding(context);
        return SingleChildScrollView(
          primary: false,
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (box.maxHeight - padding.vertical).clamp(
                0,
                double.infinity,
              ),
            ),
            child: AssistantPage.column(
              alignment: Alignment.center,
              kit.swap<bool>(
                talk.entries.isEmpty,
                (context, empty) => empty
                    ? _empty(context)
                    : const SizedBox(width: double.infinity),
                at: Alignment.center,
              ),
            ),
          ),
        );
      },
    ),
  );

  /// What was said, and under it what there is to do next.
  Widget _said(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      kit.rows<AssistantEntry>(
        talk.entries.toList(),
        keyOf: (e) => e.id,
        builder: (context, e) => Padding(
          padding: EdgeInsets.only(
            top: e == talk.entries.firstOrNull
                ? 0
                : e is AssistantSaid
                ? kit.gap
                : kit.aroundWork,
          ),
          child: RepaintBoundary(
            child: ListenableBuilder(
              listenable: e,
              builder: (context, _) => switch (e) {
                AssistantSaid() => KeyedSubtree(
                  key: GlobalObjectKey(e),
                  child: _question(context, e),
                ),
                AssistantWork() => _work(context, e),
                AssistantAnswer() => _Answer(kit: kit, w: w, answer: e),
              },
            ),
          ),
        ),
      ),
      kit.swap<String>(
        talk.paused
            ? 'stopped'
            : talk.entries.isEmpty
            ? ''
            : talk.offers.map((t) => t.name).join(' '),
        (context, next) => switch (next) {
          '' => const SizedBox(width: double.infinity),
          'stopped' => Padding(
            padding: EdgeInsets.only(top: kit.small),
            child: Row(
              children: [
                Flexible(child: Text(w.stopped, style: kit.quiet(context))),
                SizedBox(width: kit.small),
                kit.quietButton(w.goOn, talk.goOn),
              ],
            ),
          ),
          _ => Padding(
            padding: EdgeInsets.only(top: kit.gap),
            child: _more(context, [
              for (final thing in AssistantThing.values)
                if (next.split(' ').contains(thing.name)) thing,
            ]),
          ),
        },
      ),
    ],
  );

  // A small offer keeps to one line, so in large text the rest are offered as
  // at the start. On a phone they stand one under the other, clear of the way
  // to the newest message at the line's end.
  Widget _more(BuildContext context, List<AssistantThing> things) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.4) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.small,
        children: [for (final thing in things) _offer(context, thing, true)],
      );
    }
    final offers = [for (final thing in things) _offer(context, thing, false)];
    return AssistantPage.onPhone(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: offers,
          )
        : Wrap(spacing: 8, runSpacing: 8, children: offers);
  }

  Widget _empty(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          w.assistantGreeting,
          textAlign: TextAlign.center,
          style: kit.greeting(context),
        ),
      ),
      SizedBox(height: kit.gap),
      for (final (i, pair) in [
        AssistantThing.values.sublist(0, 2),
        AssistantThing.values.sublist(2),
      ].indexed) ...[
        if (i > 0) SizedBox(height: kit.small),
        StintColumns(
          minWidth: 220,
          spacing: kit.small,
          children: [for (final thing in pair) _offer(context, thing, true)],
        ),
      ],
    ],
  );

  Widget _offer(BuildContext context, AssistantThing thing, bool large) =>
      KeyedSubtree(
        key: ValueKey('assistant-${thing.name}'),
        child: kit.offer(
          context,
          thing,
          talk.askFor(thing, w),
          () => _pick(thing),
          large: large,
        ),
      );

  Widget _question(BuildContext context, AssistantSaid e) => kit.said(
    context,
    e.text(w),
    voice: switch (e.voice) {
      null => null,
      final voice => _Voice(kit: kit, w: w, voice: voice),
    },
  );

  Widget _work(BuildContext context, AssistantWork e) => kit.fold(
    // The mark alone says that it stopped; every other state is in the title.
    mark: kit.mark(
      e.state,
      label: e.state == RawWorkState.paused ? w.stopped : '',
    ),
    title: kit.swap<String>(e.title(w), (context, words) => Text(words)),
    child: kit.rows<int>(
      [for (var i = 0; i < e.steps.length; i++) i],
      keyOf: (i) => i,
      spacing: 6,
      builder: (context, i) => MergeSemantics(
        child: Marked(
          kit: kit,
          mark: kit.mark(e.steps[i].$2),
          style: kit.quiet(context),
          child: Text(e.steps[i].$1(w)),
        ),
      ),
    ),
  );

  Widget _foot(BuildContext context) {
    final speaking = talk.dictation;
    return AssistantPage.column(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kit.swap<AssistantDictation?>(
            speaking,
            (context, spoken) => spoken == null
                ? CommentField(
                    controller: talk.field,
                    busy: talk.busy && !talk.paused,
                    onSend: talk.send,
                    builder: (context, text, _) => kit.field(
                      context,
                      w,
                      controller: text,
                      focusNode: _field,
                      busy: talk.busy && !talk.paused,
                      onSend: talk.send,
                      onStop: talk.stop,
                      onVoice: talk.speak,
                    ),
                  )
                : _speaking(context, spoken),
          ),
          // While a phone's keyboard is up, the talk has the room.
          WithKeyboard(
            builder: (context, keyboard) => keyboard > 0
                ? SizedBox(height: kit.small)
                : Padding(
                    padding: EdgeInsets.only(top: kit.small / 2),
                    // A line of its own to a screen reader, not a part of the
                    // title.
                    child: Semantics(
                      container: true,
                      child: Text(
                        w.assistantDemo,
                        textAlign: TextAlign.center,
                        style: kit.quiet(context),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _speaking(BuildContext context, AssistantDictation spoken) =>
      ListenableBuilder(
        listenable: spoken,
        builder: (context, _) {
          final words = talk.askFor(spoken.thing, w);
          final come = (words.length * spoken.share).round();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              // Quiet for a screen reader until the message is sent.
              ExcludeSemantics(
                child: Text(
                  come == 0 ? w.listening : words.substring(0, come),
                  textAlign: TextAlign.center,
                  style: come == 0 ? kit.quiet(context) : kit.body(context),
                ),
              ),
              kit.speaking(
                context,
                w,
                bars: kit.recording(w, spoken.level),
                length: voiceTime(w, spoken.length),
                onCancel: talk.cancelSpeech,
                onSend: talk.endSpeech,
              ),
            ],
          );
        },
      );
}

/// Tab's order without the element a browser's own menu needs over words that
/// can be selected: it takes the focus, and shows nothing.
class _PastTheBrowsersMenu extends ReadingOrderTraversalPolicy {
  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) => super.sortDescendants(
    descendants.where(
      (node) =>
          node == currentNode ||
          node.context?.findAncestorWidgetOfExactType<PlatformViewLink>() ==
              null,
    ),
    currentNode,
  );
}

/// A sound's length or place, as minutes and seconds.
String voiceTime(StintWords w, Duration time) =>
    '${w.number(time.inMinutes)}:'
    '${w.number(time.inSeconds % 60).padLeft(2, w.number(0))}';

/// A mark on the first line of [child], however many lines it takes.
class Marked extends StatelessWidget {
  const Marked({
    super.key,
    required this.kit,
    required this.mark,
    required this.style,
    required this.child,
  });

  final AssistantKit kit;
  final Widget mark;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height:
            MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            (style.height ?? 1.2),
        child: Center(widthFactor: 1, child: mark),
      ),
      SizedBox(width: kit.beside),
      Expanded(
        child: DefaultTextStyle.merge(style: style, child: child),
      ),
    ],
  );
}

/// An answer: its place, then its paragraphs as they come, then its card and
/// what can be done with it.
class _Answer extends StatelessWidget {
  const _Answer({required this.kit, required this.w, required this.answer});

  final AssistantKit kit;
  final StintWords w;
  final AssistantAnswer answer;

  @override
  Widget build(BuildContext context) {
    final shown = <Widget>[];
    var start = 0;
    for (final (i, paragraph) in answer.paragraphs.indexed) {
      final text = paragraph(w);
      final come = answer.done ? text.length : answer.come - start;
      start += text.length;
      if (come < 1) break;
      final done = come >= text.length;
      shown.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : kit.small),
          child: _Paragraph(
            key: ValueKey(i),
            text: done ? text : text.substring(0, come),
            done: done || answer.left,
            build: (context, text) => kit.arriving(
              TextSpan(text: text),
              done: done || answer.left,
              // The first comes with the change from its placeholder.
              isNew: i > 0 && !done,
              style: kit.body(context),
            ),
          ),
        ),
      );
    }
    final card = answer.done ? answer.card : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kit.swap<bool>(
          shown.isNotEmpty,
          (context, ready) => ready
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: shown,
                )
              : answer.left
              ? const SizedBox(width: double.infinity)
              : kit.waiting(),
        ),
        // The card comes once the words that lead to it are read.
        kit.rows<Object>(
          [?card, if (answer.whole) 'copy'],
          keyOf: (part) => part is String ? part : 'card',
          builder: (context, part) => Padding(
            padding: EdgeInsets.only(top: part is String ? 4 : kit.small),
            child: part is AssistantCard
                ? _Card(kit: kit, w: w, card: part)
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Transform.translate(
                      offset: Offset(
                        Directionality.of(context) == TextDirection.ltr
                            ? -kit.quietInset
                            : kit.quietInset,
                        0,
                      ),
                      child: _Copy(kit: kit, w: w, answer: answer),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// Builds again only when its own text has grown.
class _Paragraph extends StatefulWidget {
  const _Paragraph({
    super.key,
    required this.text,
    required this.done,
    required this.build,
  });

  final String text;
  final bool done;
  final Widget Function(BuildContext context, String text) build;

  @override
  State<_Paragraph> createState() => _ParagraphState();
}

class _ParagraphState extends State<_Paragraph> {
  Widget? _built;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _built = null;
  }

  @override
  void didUpdateWidget(_Paragraph old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || old.done != widget.done) _built = null;
  }

  @override
  Widget build(BuildContext context) =>
      _built ??= RepaintBoundary(child: widget.build(context, widget.text));
}

/// Copies an answer, and says so for two seconds.
class _Copy extends StatefulWidget {
  const _Copy({required this.kit, required this.w, required this.answer});

  final AssistantKit kit;
  final StintWords w;
  final AssistantAnswer answer;

  @override
  State<_Copy> createState() => _CopyState();
}

class _CopyState extends State<_Copy> {
  int _copied = 0;

  Future<void> _copy() async {
    final words = widget.w.copied;
    await Clipboard.setData(
      ClipboardData(text: widget.answer.copyOf(widget.w)),
    );
    if (!mounted) return;
    final time = ++_copied;
    setState(() {});
    if (MediaQuery.supportsAnnounceOf(context)) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        words,
        Directionality.of(context),
      );
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted && time == _copied) setState(() => _copied = 0);
  }

  @override
  Widget build(BuildContext context) => widget.kit.swap<bool>(
    _copied > 0,
    (context, copied) => widget.kit.quietButton(
      copied ? widget.w.copied : widget.w.copy,
      _copy,
      icon: widget.kit.copyIcon(copied: copied),
    ),
  );
}

/// A card as its data has it, folding into its outcome.
class _Card extends StatefulWidget {
  const _Card({required this.kit, required this.w, required this.card});

  final AssistantKit kit;
  final StintWords w;
  final AssistantCard card;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  final _outcome = FocusNode(debugLabel: 'Outcome');
  // Round the open card's controls, to tell whether the focus is among them.
  final _open = FocusNode(
    debugLabel: 'Card',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _folded = false;

  AssistantKit get kit => widget.kit;
  StintWords get w => widget.w;
  AssistantCard get card => widget.card;

  @override
  void initState() {
    super.initState();
    _folded = card.outcome != null;
    card.addListener(_changed);
  }

  @override
  void dispose() {
    card.removeListener(_changed);
    _outcome.dispose();
    _open.dispose();
    super.dispose();
  }

  // The button that folded the card, or opened it again, goes with it: a
  // keyboard goes on with what stands in its place.
  void _changed() {
    final folded = card.outcome != null;
    if (folded == _folded) return;
    _folded = folded;
    final had = folded ? _open.hasFocus : _outcome.hasFocus;
    if (!had) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (folded) {
        _outcome.requestFocus();
      } else {
        _open.traversalDescendants.firstOrNull?.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: card,
    builder: (context, _) => kit.card(
      context,
      kit.swap<AssistantOutcome?>(
        card.outcome,
        (context, outcome) => outcome == null
            ? Focus.withExternalFocusNode(
                focusNode: _open,
                child: Builder(builder: _content),
              )
            : _line(context, outcome),
      ),
    ),
  );

  Widget _line(BuildContext context, AssistantOutcome outcome) {
    final text = Text(outcome.text(w));
    final words = outcome.state == null
        ? DefaultTextStyle.merge(style: kit.quiet(context), child: text)
        : Marked(
            kit: kit,
            mark: kit.mark(outcome.state!, label: ''),
            style: kit.body(context),
            child: text,
          );
    final button = kit.quietButton(
      outcome.action(w),
      outcome.onAction,
      focusNode: _outcome,
    );
    final action =
        textWidth(context, outcome.action(w), kit.body(context)) +
        2 * kit.quietInset;
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth < MediaQuery.textScalerOf(context).scale(290) ||
              // Large letters, as Pixel's: half of the line is the words'.
              action > box.maxWidth / 2
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [words, button],
            )
          : Row(
              children: [
                Expanded(child: words),
                SizedBox(width: kit.small),
                button,
              ],
            ),
    );
  }

  /// Side by side, or on a narrow card in lines with the value at the end.
  Widget _figures(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final figures = [
        for (final f in card.figures)
          (
            f.label(w),
            _Rolling(
              value: f.value,
              // On one line, smaller where it is too long for that.
              build: (context, value) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: kit.count(
                  value,
                  (n) => f.format(w, n.round()),
                  kit.figureStyle(context),
                ),
              ),
            ),
          ),
      ];
      if (box.maxWidth >=
          MediaQuery.textScalerOf(context).scale(130) * figures.length) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: kit.small,
          children: [
            for (final (label, value) in figures)
              Expanded(child: kit.figure(context, label, value)),
          ],
        );
      }
      return Column(
        spacing: 6,
        children: [
          for (final (label, value) in figures)
            MergeSemantics(
              child: Row(
                spacing: kit.small,
                children: [
                  Expanded(child: Text(label, style: kit.quiet(context))),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * .6),
                    child: value,
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _content(BuildContext context) {
    final title = Semantics(
      header: true,
      child: Text(card.title(w), style: kit.strong(context)),
    );
    final lines = card.lines(w);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: kit.small,
      children: [
        if (card.state case final state?)
          Marked(
            kit: kit,
            mark: kit.mark(state),
            style: kit.strong(context),
            child: title,
          )
        else
          title,
        if (card.bars.isNotEmpty) kit.bars(context, w, card.bars),
        if (card.figures.isNotEmpty) _figures(context),
        if (lines.isNotEmpty) kit.change(context, w, lines),
        if (card.rows.isEmpty)
          _buttons()
        else
          _ComingRows(kit: kit, w: w, card: card, after: _buttons),
      ],
    );
  }

  Widget _buttons() => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final b in card.buttons)
        kit.button(b.label(w), b.onPressed, main: b.main),
    ],
  );
}

/// A figure that rolls up from nothing when it comes.
class _Rolling extends StatefulWidget {
  const _Rolling({required this.value, required this.build});

  final int value;
  final Widget Function(BuildContext context, int value) build;

  @override
  State<_Rolling> createState() => _RollingState();
}

class _RollingState extends State<_Rolling> {
  bool _come = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _come = true);
    });
  }

  // A screen reader gets the figure, not its way there.
  @override
  Widget build(BuildContext context) =>
      widget.build(context, _come ? widget.value : 0);
}

/// A card's rows, which come one after the other the first time, and last what
/// stands [after] them: no button moves away under a pointer.
class _ComingRows extends StatefulWidget {
  const _ComingRows({
    required this.kit,
    required this.w,
    required this.card,
    required this.after,
  });

  final AssistantKit kit;
  final StintWords w;
  final AssistantCard card;
  final Widget Function() after;

  @override
  State<_ComingRows> createState() => _ComingRowsState();
}

class _ComingRowsState extends State<_ComingRows>
    with SingleTickerProviderStateMixin {
  static const _step = Duration(milliseconds: 160);
  late final Ticker _clock = createTicker(_tick);
  int _come = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_come > 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _come = widget.card.rows.length + 1;
    } else {
      _come = 1;
      _clock.start();
    }
  }

  void _tick(Duration gone) {
    final come = 1 + gone.inMilliseconds ~/ _step.inMilliseconds;
    if (come == _come) return;
    if (come > widget.card.rows.length) _clock.stop();
    setState(() => _come = come);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kit = widget.kit, w = widget.w, card = widget.card;
    final rows = card.rows.take(_come).toList();
    final leads = kit
        .quiet(context)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // As wide as the widest of them, which a typeface of one width makes wide.
    final room = [
      MediaQuery.textScalerOf(context).scale(98),
      for (final row in card.rows)
        textWidth(context, row.lead(w), leads).ceilToDouble() + 16,
    ].reduce(max);
    final list = kit.rows<AssistantRow>(
      rows,
      keyOf: (row) => row.id,
      builder: (context, row) {
        final words = [
          Text(row.title(w), style: kit.body(context)),
          Text(row.note(w), style: kit.quiet(context)),
        ];
        final lead = Text(row.lead(w), style: leads);
        return kit.row(
          context,
          first: card.rows.firstOrNull?.id == row.id,
          child: Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final narrow =
                          box.maxWidth <
                          MediaQuery.textScalerOf(context).scale(300);
                      return narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [lead, words.first],
                            )
                          : Row(
                              children: [
                                SizedBox(width: room, child: lead),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: words,
                                  ),
                                ),
                              ],
                            );
                    },
                  ),
                ),
              ),
              if (card.onRemove case final remove?)
                kit.remove(w.takeOut(row.title(w)), () => remove(row)),
            ],
          ),
        );
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        list,
        kit.rows<bool>(
          [if (_come > card.rows.length) true],
          keyOf: (_) => 'after',
          builder: (context, _) => Padding(
            padding: EdgeInsets.only(top: kit.small),
            child: widget.after(),
          ),
        ),
      ],
    );
  }
}

/// A spoken message to play back. The page runs its clock; there is no sound.
class _Voice extends StatefulWidget {
  const _Voice({required this.kit, required this.w, required this.voice});

  final AssistantKit kit;
  final StintWords w;
  final AssistantVoice voice;

  @override
  State<_Voice> createState() => _VoiceState();
}

class _VoiceState extends State<_Voice> with SingleTickerProviderStateMixin {
  late final Ticker _clock = createTicker(_tick);
  Duration _from = Duration.zero, _at = Duration.zero;

  Duration get _length => widget.voice.length;

  void _tick(Duration gone) => setState(() {
    _at = _from + gone;
    if (_at >= _length) {
      _at = Duration.zero;
      _clock.stop();
    }
  });

  void _press() => setState(() {
    if (_clock.isActive) {
      _clock.stop();
    } else {
      _from = _at;
      _clock.start();
    }
  });

  void _seek(Duration to) => setState(() {
    final played = _clock.isActive;
    _clock.stop();
    _from = _at = to;
    if (played) _clock.start();
  });

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 260),
    child: Row(
      spacing: 10,
      children: [
        widget.kit.play(widget.w, playing: _clock.isActive, onPressed: _press),
        Expanded(
          child: widget.kit.sound(
            widget.w,
            widget.voice.levels,
            position: _at,
            length: _length,
            onSeek: _seek,
          ),
        ),
        Text(
          voiceTime(widget.w, _at == Duration.zero ? _length : _at),
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    ),
  );
}
