part of '../stint_keycap.dart';

/// Whose turn it is among the questions on Today. The first of them is up: its
/// answers are lit, and the keyboard's own number keys press them.
class _Turn extends InheritedWidget {
  const _Turn({required this.up, required super.child});

  final bool up;

  /// Null where the questions don't wait in a row, as in a talk.
  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Turn>()?.up;

  @override
  bool updateShouldNotify(_Turn oldWidget) => up != oldWidget.up;
}

/// The answers to a question, a key for each, the first the one an agent would
/// give.
class _Answers extends StatefulWidget {
  const _Answers(this.answers);

  final List<(String, VoidCallback)> answers;

  @override
  State<_Answers> createState() => _AnswersState();
}

class _AnswersState extends State<_Answers> {
  // By their places, which stay where they are in every language.
  static final _keys = [
    {PhysicalKeyboardKey.digit1, PhysicalKeyboardKey.numpad1},
    {PhysicalKeyboardKey.digit2, PhysicalKeyboardKey.numpad2},
    {PhysicalKeyboardKey.digit3, PhysicalKeyboardKey.numpad3},
  ];

  /// The answer whose key on the keyboard is held down.
  int? down;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// Whether the answers carry their numbers: there is a keyboard at the window
  /// and Maya has not turned them off.
  bool get _numbered =>
      (context.findAncestorWidgetOfExactType<_Turn>()?.up ?? false) &&
      context.desk.beside &&
      context.desk.numberKeys;

  /// Whether a number means an answer now, and not something over the page or a
  /// shortcut of the browser's.
  bool get _listening {
    final keyboard = HardwareKeyboard.instance;
    final focused = FocusManager.instance.primaryFocus?.context;
    return _numbered &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        context.crew.c.tourStep == null &&
        !keyboard.isAltPressed &&
        !keyboard.isControlPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isShiftPressed &&
        focused?.findAncestorWidgetOfExactType<EditableText>() == null;
  }

  // The key goes down with the one on the keyboard, and answers as it comes up.
  bool _onKey(KeyEvent event) {
    if (!mounted) return false;
    final i = _keys.indexWhere((keys) => keys.contains(event.physicalKey));
    if (i < 0 || i >= widget.answers.length) return false;
    switch (event) {
      case KeyDownEvent() when _listening:
        setState(() => down = i);
        return true;
      case KeyRepeatEvent():
        return down == i;
      case KeyUpEvent() when down == i:
        final answers = _listening;
        setState(() => down = null);
        if (answers) widget.answers[i].$2();
        return true;
      case _:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final up = _Turn.of(context), numbered = _numbered;
    final keys = [
      for (final (i, (label, answer)) in widget.answers.indexed)
        _AnswerKey(
          label,
          number: i < _keys.length ? i + 1 : null,
          numbered: numbered,
          // One coloured key to a page: of several questions, on the one that
          // is up.
          main: i == 0 && up != false,
          beside: i > 0 && up != false,
          down: down == i,
          onPressed: answer,
        ),
    ];
    return Wrap(
      spacing: KeycapSpacing.small,
      runSpacing: KeycapSpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: keys,
    );
  }
}

class _AnswerKey extends StatelessWidget {
  const _AnswerKey(
    this.label, {
    required this.number,
    required this.numbered,
    required this.main,
    required this.beside,
    required this.down,
    required this.onPressed,
  });

  final String label;

  /// Its key on the keyboard, printed in its corner while it is [numbered].
  final int? number;
  final bool numbered;
  final bool main;

  /// Whether it stands beside the [main] one, as deep, as high and on its line.
  final bool beside;
  final bool down;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme;
    final number = this.number;
    // The answer an agent would give is a whole key, and so are those beside it.
    final full = main || beside;
    final strength = full ? KeycapStrength.full : KeycapStrength.half;
    final corner = full && theme.legend != KeycapLegendPlacement.centred;
    final quick = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final face = keycapKeyDecoration(
          theme,
          main ? KeycapKind.accent : KeycapKind.alpha,
          {...states, if (down) WidgetState.pressed},
          backlit: !MediaQuery.highContrastOf(context),
          strength: strength,
          ground: KeycapGroundScope.of(context),
        );
        final words = theme.textTheme.label.copyWith(color: face.legend);
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 64,
              minHeight: KeycapMetrics.grown(
                context,
                keycapHeight(theme, strength),
                words,
              ),
            ),
            child: AnimatedKeycapCap(
              decoration: face,
              walls: keycapWalls(theme, theme.controlHeight, strength),
              child: Stack(
                alignment: corner
                    ? keycapLegendAlignment(theme)
                    : Alignment.center,
                children: [
                  if (number != null)
                    PositionedDirectional(
                      top: 1,
                      end: 6,
                      child: AnimatedOpacity(
                        opacity: numbered ? 1 : 0,
                        duration: quick,
                        child: Text(
                          context.words.number(number),
                          style: theme.textTheme.legend.copyWith(
                            color: face.legend,
                            fontSize: 11,
                            height: 14 / 11,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  AnimatedPadding(
                    duration: quick,
                    padding: corner
                        ? keycapLegendPadding(theme, 18)
                        : EdgeInsetsDirectional.only(
                            start: 14,
                            end: numbered ? 20 : 14,
                          ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: words,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
