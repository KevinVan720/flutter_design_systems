part of '../stint_backlit.dart';

/// Stint's pages on a wall that stays dark. A lamp burns behind what runs and
/// behind the question that comes next; answered, it goes to the one after.
class _WallKit extends StudioKit {
  const _WallKit();

  // Room.

  @override
  double get gutter => 40;
  @override
  double get bare => 0;
  @override
  double get columnGap => 24;
  // A mark and the words after it stand as far apart in every list.
  @override
  double along(double gap) => gap == 10 ? 12 : gap;
  // In the report a teammate's face is as wide as a project's mark under it.
  @override
  double get faceOverMarks => 32;
  @override
  double get signInset => _Key.inset;

  // Words and marks.

  @override
  StudioText text(BuildContext context) {
    final theme = context.lit, c = theme.colors, t = theme.textTheme;
    final quiet = t.secondary.copyWith(color: c.inkMuted);
    return StudioText(
      title: t.heading.copyWith(color: c.ink),
      name: t.bodyStrong.copyWith(color: c.ink),
      row: t.bodyStrong.copyWith(color: c.ink),
      body: t.reading.copyWith(color: c.ink),
      reading: t.body.copyWith(color: c.ink),
      quiet: quiet,
      small: quiet.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      heading: t.label.copyWith(color: c.ink),
      faint: c.inkMuted,
      good: c.success,
      goodGround: c.success.withValues(alpha: .12),
      bad: c.danger,
    );
  }

  @override
  Widget sign(StudioSign sign, {double? size, Color? color}) =>
      BacklitIcon(_signs[sign]!, size: size, color: color);

  @override
  Widget signMark(BuildContext context, StudioSign sign, {String? who}) =>
      SizedBox.square(
        dimension: 36,
        child: Center(
          child: BacklitIcon(
            _signs[sign]!,
            size: 24,
            color: context.lit.colors.inkMuted,
          ),
        ),
      );

  @override
  Widget face(BuildContext context, String who, {double size = 36}) =>
      _Face(who, size: size);

  @override
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  }) => SizedBox.square(
    dimension: small ? 32 : 40,
    child: Center(
      child: BacklitIcon(
        _signOf(context, project),
        size: small ? 22 : 28,
        color: context.lit.colors.inkMuted,
      ),
    ),
  );

  @override
  Color? nameColor(BuildContext context, String who) => null;

  @override
  Widget dot(BuildContext context, String who) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _barColor(context, who),
      ),
    ),
  );

  /// The light's two colours and what lies between them.
  Color _barColor(BuildContext context, String? who, [int i = 0]) {
    final theme = context.lit, lamps = theme.lamps;
    final n = who == null ? i : everybody.indexOf(who);
    final light = Color.lerp(
      lamps.upper,
      lamps.lower,
      const [0.0, 1.0, .5, .25, .75][n % 5],
    )!;
    // On a light wall it needs more body.
    return theme.colors.brightness == Brightness.light
        ? Color.lerp(light, theme.colors.ink, .22)!
        : light;
  }

  @override
  Widget state(RawWorkState state, {double? size, String? label}) => Builder(
    // The teammate at work is lit, not the mark.
    builder: (context) => BacklitWorkMark(
      style: context.unlit,
      state: state,
      size: size ?? 20,
      semanticLabel: label,
    ),
  );

  @override
  Widget badge(int count, String label) => _Count(count, label: label);

  @override
  Widget count(BuildContext context, int value) => BacklitCounter(
    value: value,
    format: (value) => context.words.number(value.round()),
    textStyle: text(context).quiet,
  );

  // A page.

  @override
  Widget page(
    BuildContext context, {
    required String title,
    VoidCallback? back,
    List<Widget> acts = const [],
    bool whole = false,
    bool scroll = true,
    Widget? footer,
    required Widget body,
  }) => _Page(
    bar: _Bar(title: title, back: back, acts: acts),
    scroll: scroll,
    bleeds: body is _TalkFrame,
    footer: footer,
    body: body,
  );

  @override
  Widget talkPage(
    BuildContext context, {
    required Widget mark,
    required String title,
    required List<String> facts,
    required StudioViews views,
    Widget? act,
    VoidCallback? back,
    required bool scroll,
    required Widget body,
  }) => _Page(
    bar: _Bar(
      mark: mark,
      title: title,
      facts: context.isPhone ? facts.lastOrNull : facts.join(context.words.dot),
      back: back,
      acts: [?act],
      under: views.names.length > 1 ? this.views(context, views) : null,
    ),
    scroll: scroll,
    bleeds: !scroll,
    body: body,
  );

  @override
  Route<void> route(WidgetBuilder builder) =>
      BacklitPageRoute<void>(builder: builder);

  @override
  EdgeInsets margins(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _Page.marginOf(context));

  /// Beside its bar.
  @override
  bool get newBesideBar => true;

  @override
  Widget views(BuildContext context, StudioViews views, {bool wide = false}) =>
      LayoutBuilder(
        builder: (context, box) {
          final counts = views.counts;
          final counted = [
            if (counts != null)
              for (final (i, name) in views.names.indexed) '$name ${counts[i]}',
          ];
          final fits =
              counted.isNotEmpty &&
              widthOfAll(context, [
                        for (final name in counted) TextSpan(text: name),
                      ], context.lit.textTheme.label) +
                      2 * _Tabs.side * counted.length +
                      8 <=
                  box.maxWidth;
          final all = wide || context.isPhone;
          final names = fits ? counted : views.names;
          final tabs = _Tabs(
            wide: all,
            label: views.label,
            open: views.open,
            onChanged: views.onChanged,
            names: names,
            badges: views.badges,
          );
          return Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: all ? null : 1,
            heightFactor: 1,
            child: all
                ? StintEvenly(
                    names: names,
                    style: context.lit.textTheme.label,
                    room: (box.maxWidth - 8) / names.length - 8,
                    beside: {
                      for (final MapEntry(:key, :value) in views.badges.entries)
                        if (value.$1 > 0) key: 28,
                    },
                    child: tabs,
                  )
                : tabs,
          );
        },
      );

  // What a page is made of.

  @override
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  }) {
    final crew = context.crew;
    switch (kind) {
      case StudioCard.message:
        // Its lamp burns while it waits for an answer.
        final message = switch (context.widget) {
          MessageCard(:final message) => message,
          _ => null,
        };
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SizedBox(
            width: double.infinity,
            child: _Panel(
              lit: crew.needs.any(
                (need) => need is CardNeed && identical(need.message, message),
              ),
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        );
      case StudioCard.agent:
        final task = context.host.c.draft?.task;
        final waits = task != null && crew.stageOf(task) == Stage.needsYou;
        return _Panel(lit: waits, child: child);
      case StudioCard.picked:
        return _Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: child,
        );
      case _:
        return child;
    }
  }

  @override
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      _Heading(title, end: trailing),
      title == context.words.atWorkNow ? _Runs(child: child) : child,
    ],
  );

  /// Each question is a panel. The lamp burns behind the first; when that is
  /// answered it goes to the next.
  @override
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 20),
    child: _Panel(
      lit: first,
      padding: const EdgeInsets.all(20),
      child: _Quiet(child: child),
    ),
  );

  /// What a project is about lies beside its talk, clear of the window's edge.
  @override
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => page(
    side == null
        ? body
        : body is! TalkView
        ? together(body, side)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: PagePart(child: body)),
              SizedBox(
                width: 320 + _Page.marginOf(context),
                child: PagePart(
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    child: StintRoom(
                      padding: EdgeInsetsDirectional.only(
                        top: 16,
                        end: _Page.marginOf(context),
                        bottom: 32,
                      ),
                      child: side,
                    ),
                  ),
                ),
              ),
            ],
          ),
  );

  @override
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null) ...[
        _Heading(title, end: stintText(aside)),
        const SizedBox(height: 8),
      ],
      ...rows,
    ],
  );

  @override
  Widget row(
    BuildContext context, {
    Key? key,
    Widget? leading,
    required String title,
    int titleLines = 2,
    String? facts,
    int? factLines,
    Widget? trailing,
    Widget? act,
    bool selected = false,
    bool opensHere = false,
    VoidCallback? onPressed,
    VoidCallback? onHold,
  }) => _Line(
    key: key,
    leading: leading,
    title: title,
    titleLines: titleLines,
    facts: facts,
    factLines: factLines,
    trailing: trailing,
    act: act,
    selected: selected,
    onPressed: onPressed,
    onHold: onHold,
  );

  @override
  Widget line(BuildContext context) => const BacklitDivider();

  @override
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  }) {
    final theme = context.lit;
    return BacklitSurface(
      effects: theme.effects,
      face: BacklitFace.opening(fill: theme.colors.open, radius: 14, touch: 0),
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget terms(
    BuildContext context,
    List<(String, String, VoidCallback?)> terms,
  ) => _Terms(terms);

  @override
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  ) => BacklitAccordion<int>(
    framed: false,
    children: [
      for (final (i, fold) in folds.indexed)
        BacklitDisclosure(
          value: i,
          title: Text(fold.title),
          trailing: Text(fold.facts, style: text(context).quiet),
          child: fold.child,
        ),
    ],
  );

  @override
  Widget empty(
    BuildContext context, {
    required String title,
    String? body,
    String? act,
    StudioSign? sign,
    VoidCallback? onAct,
  }) => BacklitStatusView(
    icon: _signs[sign ?? StudioSign.open],
    title: Text(title),
    message: stintText(body),
    actions: [
      if (act != null) button(context, act, onAct, act: StudioAct.main),
    ],
  );

  @override
  Widget loading(BuildContext context, String label) => Semantics(
    container: true,
    label: label,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [BacklitSkeleton(), BacklitSkeleton(), BacklitSkeleton()],
      ),
    ),
  );

  @override
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  }) => BacklitStatusView(
    icon: BacklitIcons.warning,
    title: Text(title),
    message: Text(help),
    actions: [button(context, context.words.retry, onRetry)],
  );

  // What a person presses.

  /// The style of a button or a choice in a line of words [like] these: it is
  /// as large as they are.
  static BacklitStyle _inLine(TextStyle like) => BacklitStyle(
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: like.fontSize, height: like.height),
    ),
  );

  @override
  Widget button(
    BuildContext context,
    String label,
    VoidCallback? onPressed, {
    StudioAct act = StudioAct.plain,
    Widget? sign,
    bool small = false,
    bool wide = false,
  }) {
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    final words = Text(label);
    final button = switch (act) {
      // Its lamp burns with the one behind its panel.
      StudioAct.main => Builder(
        builder: (context) => BacklitButton.primary(
          style: _Lamp.of(context) ? context.faint : context.unlit,
          icon: icon,
          onPressed: onPressed,
          child: words,
        ),
      ),
      StudioAct.quiet => BacklitButton.text(
        style: small ? _inLine(text(context).quiet) : null,
        icon: icon,
        onPressed: onPressed,
        child: words,
      ),
      _ => BacklitButton(
        icon: icon,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: words,
      ),
    };
    return wide ? SizedBox(width: double.infinity, child: button) : button;
  }

  @override
  Widget signButton(
    BuildContext context,
    StudioSign sign,
    String label,
    VoidCallback? onPressed, {
    String? hint,
    bool small = false,
    (int, String)? badge,
  }) {
    final button = _Key(
      _signs[sign]!,
      label: label,
      hint: hint,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, final label) when count > 0 => BacklitBadge(
        label: context.words.number(count),
        semanticLabel: label,
        child: button,
      ),
      // It ends the line of the search.
      _ when sign == StudioSign.filters => _AtEnd(child: button),
      _ => button,
    };
  }

  @override
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  }) {
    Widget no({bool wide = false}) =>
        button(context, other.$1, other.$2, wide: wide);
    Widget yes({bool wide = false}) =>
        button(context, main.$1, main.$2, act: StudioAct.main, wide: wide);
    return context.isPhone
        ? StintPair(
            first: no(wide: true),
            second: yes(wide: true),
            measureFirst: no(),
            measureSecond: yes(),
            spacing: 12,
          )
        : Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [no(), yes()],
          );
  }

  @override
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  }) => _Fold(label, open: open, onPressed: onPressed);

  @override
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  }) => Semantics(
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => AnimatedScale(
        scale: states.contains(WidgetState.pressed)
            ? .94
            : states.contains(WidgetState.focused)
            ? 1.1
            : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 90),
        child: child,
      ),
    ),
  );

  @override
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  }) {
    final name = options.firstWhere((option) => option.$1 == value).$2;
    return BacklitMenu(
      semanticLabel: label,
      entries: [
        for (final (option, name) in options)
          BacklitMenuEntry(
            label: name,
            checked: option == value,
            onPressed: () => onChanged(option),
          ),
      ],
      builder: (context, anchor) => Semantics(
        container: true,
        button: true,
        expanded: anchor.isOpen,
        label: '$label: $name',
        onTap: anchor.toggle,
        excludeSemantics: true,
        child: BacklitButton(
          onPressed: anchor.toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const BacklitIcon(BacklitIcons.chevronDown, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget choice<T extends Object>(
    BuildContext context, {
    required String label,
    required T? value,
    required List<(T, String)> options,
    bool wide = false,
    bool clears = false,
    required ValueChanged<T?> onChanged,
  }) {
    final segments = [
      for (final (value, name) in options)
        BacklitSegment(value: value, label: name),
    ];
    return clears
        ? BacklitToggleGroup<T>(
            style: _inLine(text(context).reading).merge(context.unlit),
            semanticLabel: label,
            multiSelectionEnabled: false,
            selected: {?value},
            onSelectionChanged: (chosen) => onChanged(chosen.firstOrNull),
            options: segments,
          )
        : BacklitSegmentedButton<T>(
            style: context.unlit,
            semanticLabel: label,
            expanded: wide,
            segments: segments,
            value: value,
            onChanged: onChanged,
          );
  }

  @override
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final text = this.text(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Text(label, style: text.row)),
                if (note != null) Text(note, style: text.quiet),
              ],
            ),
          ),
          BacklitSwitch(
            style: context.faint,
            semanticLabel: label,
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required String Function(double value) say,
    required ValueChanged<double> onChanged,
  }) => BacklitSlider(
    style: context.faint,
    semanticLabel: label,
    label: say(value),
    semanticFormatterCallback: say,
    value: value,
    min: min,
    max: max,
    // A step is a whole one.
    divisions: (max - min).round(),
    onChanged: onChanged,
  );

  @override
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  }) => remove == null
      ? BacklitChip(
          style: context.unlit,
          label: Text(label),
          selected: on ?? false,
          onSelected: (_) => onPressed?.call(),
        )
      : Semantics(
          container: true,
          button: true,
          label: remove.$1,
          onTap: remove.$2,
          excludeSemantics: true,
          child: BacklitChip(
            style: context.unlit,
            label: Text(label),
            selected: true,
            icon: const BacklitIcon(BacklitIcons.close),
            onSelected: (_) => remove.$2(),
          ),
        );

  // What a person fills in.

  @override
  Widget write(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    String? unit,
    TextEditingController? controller,
    String? value,
    int lines = 1,
    int? most,
    bool wraps = false,
    bool autofocus = false,
    required ValueChanged<String> onChanged,
  }) {
    if (value != null) {
      return _StartsWith(
        value,
        builder: (context, controller) => write(
          context,
          label: label,
          hint: hint,
          error: error,
          unit: unit,
          controller: controller,
          lines: lines,
          most: most,
          onChanged: onChanged,
        ),
      );
    }
    if (unit != null) {
      return BacklitTextField(
        labelText: label,
        controller: controller,
        suffixText: unit,
        keyboardType: TextInputType.number,
        errorText: error,
        onChanged: onChanged,
      );
    }
    return BacklitTextField(
      labelText: label,
      hintText: hint,
      errorText: error,
      controller: controller,
      minLines: lines > 1
          ? lines
          : wraps
          ? 1
          : null,
      maxLines: lines > 1
          ? most ?? 8
          : wraps
          ? 3
          : 1,
      textInputAction: wraps ? TextInputAction.done : null,
      inputFormatters: wraps
          ? [FilteringTextInputFormatter.singleLineFormatter]
          : null,
      autofocus: autofocus,
      onChanged: onChanged,
    );
  }

  @override
  Widget choose<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required T? value,
    required List<(T, String)> options,
    bool open = false,
    bool type = false,
    required ValueChanged<T> onChanged,
  }) {
    final names = {for (final (value, name) in options) value: name};
    if (open) {
      return BacklitRadioGroup<T>(
        legendText: label,
        errorText: error,
        options: [...names.keys],
        labelOf: (value) => names[value]!,
        groupValue: value,
        onChanged: onChanged,
      );
    }
    return type
        ? BacklitCombobox<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            value: value,
            requireSelection: true,
            onSelected: onChanged,
          )
        : BacklitSelect<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            items: [
              for (final (value, name) in options)
                BacklitSelectItem(value: value, label: name),
            ],
            value: value,
            onChanged: onChanged,
          );
  }

  @override
  Widget chooseSeveral<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required List<T> values,
    required List<(T, String)> options,
    bool open = false,
    required ValueChanged<List<T>> onChanged,
  }) {
    final names = {for (final (value, name) in options) value: name};
    return open
        ? BacklitCheckboxGroup<T>(
            legendText: label,
            errorText: error,
            options: [...names.keys],
            labelOf: (value) => names[value]!,
            value: values.toSet(),
            onChanged: (chosen) => onChanged([...chosen]),
          )
        : BacklitTagInput<T>(
            labelText: label,
            hintText: hint,
            errorText: error,
            options: [...names.keys],
            displayStringForOption: (value) => names[value]!,
            values: values,
            onChanged: onChanged,
          );
  }

  @override
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => BacklitDateField(
    labelText: label,
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (day) {
      if (day != null) onChanged(day);
    },
  );

  @override
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  }) => BacklitDateRangePicker(
    labelText: label,
    value: switch (value.end) {
      final end? => BacklitDateRange(start: value.start, end: end),
      null => null,
    },
    firstDate: first,
    lastDate: last,
    currentDate: studyToday,
    onChanged: (span) => onChanged(RawDateRange(span.start, span.end)),
  );

  @override
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  }) => BacklitTimeField(
    labelText: label,
    value: BacklitTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    onChanged: (time) {
      if (time != null) onChanged(time.hour * 60 + time.minute);
    },
  );

  @override
  Widget fields(BuildContext context, List<Widget> fields) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: fields,
  );

  @override
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  }) => BacklitField(labelText: label, mergeSemantics: !parts, child: child);

  @override
  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) => BacklitSearchField(
    style: _beside(context),
    hintText: hint,
    controller: controller,
    onChanged: onChanged,
  );

  @override
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  }) => BacklitPopover(
    semanticLabel: label,
    width: 460,
    align: RawPopoverAlign.end,
    // Beside an open task the list has little room: the search needs it more.
    builder: (context, anchor) =>
        StintPane.of(context) == StintPaneKind.list &&
            context.host.c.draft != null
        ? _Key(_signs[sign]!, label: button, onPressed: anchor.toggle)
        : this.button(context, button, anchor.toggle, sign: this.sign(sign)),
    content: (context, _) => Builder(builder: builder),
  );

  // A talk.

  @override
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  }) => _TalkFrame(talk: talk, field: field);

  @override
  EdgeInsets talkPadding(BuildContext context, {required bool beside}) =>
      margins(context).copyWith(top: 20, bottom: 24);

  @override
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  }) => _TalkFrame(
    talk: SingleChildScrollView(
      padding: margins(context).copyWith(top: 20, bottom: 24),
      child: form,
    ),
    field: field,
  );

  @override
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => BacklitFollowEnd(
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget field(
    BuildContext context, {
    required TextEditingController controller,
    FocusNode? focusNode,
    required String hint,
    List<RawMentionTrigger> triggers = const [],
    required ValueChanged<String> onSend,
    VoidCallback? onVoice,
  }) => _WriteField(
    controller: controller,
    focusNode: focusNode,
    hint: hint,
    triggers: triggers,
    onSend: onSend,
    onVoice: onVoice,
  );

  @override
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: well(
          context,
          Row(
            spacing: 8,
            children: [
              _Key(
                BacklitIcons.close,
                label: context.words.cancel,
                onPressed: onCancel,
              ),
              Expanded(child: BacklitSoundBars.recording(level)),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 14),
                child: Text(length, style: text(context).small),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
        ),
      ),
      BacklitIconButton.primary(
        icon: const BacklitIcon(BacklitIcons.arrowUp),
        semanticLabel: context.words.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  Widget voice(
    BuildContext context, {
    required List<double> levels,
    required Duration position,
    required Duration length,
    required bool playing,
    required VoidCallback onPlay,
    required ValueChanged<Duration> onSeek,
  }) {
    final w = context.words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        _Key(
          playing ? BacklitIcons.pause : BacklitIcons.play,
          label: playing ? w.pause : w.play,
          onPressed: onPlay,
        ),
        SizedBox(
          width: 160,
          child: BacklitSoundBars(
            levels: levels,
            position: position,
            duration: length,
            onSeek: onSeek,
            semanticLabel: w.voiceMessage,
          ),
        ),
        Text(w.playLength(length), style: text(context).small),
      ],
    );
  }

  @override
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  }) => BacklitChatBubble(
    style: context.unlit,
    text: text,
    side: own ? RawChatSide.outgoing : RawChatSide.incoming,
    position: position,
    sender: sender,
    time: time,
    status: status,
  );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  }) => BacklitArrivingText.rich(
    span,
    done: true,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget appear({required bool isNew, required Widget child}) =>
      _Appears(isNew: isNew, child: child);

  // What a card shows.

  @override
  Widget change(BuildContext context, List<RawCodeLine> lines) =>
      BacklitCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: BacklitStyle(
          textStyle: WidgetStatePropertyAll(text(context).reading),
        ),
      );

  @override
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,
    bool legend = false,
  }) => BacklitMeter.parts(
    [
      for (final (i, share) in shares.indexed)
        RawMeterPart(
          share.name,
          share.minutes.toDouble(),
          color: _barColor(context, share.who, i),
        ),
    ],
    semanticLabel: label,
    total: left == null
        ? null
        : shares.fold<double>(0, (sum, share) => sum + share.minutes) + left.$1,
    freeLabel: left?.$2,
    formatValue: (minutes) => say(minutes.round()),
    legend: legend,
  );

  @override
  Widget figures(BuildContext context, List<StudioFigure> figures) {
    final w = context.words;
    final pieces = [
      for (final figure in figures)
        BacklitStat(
          label: figure.label,
          value: figure.value ?? w.duration(figure.minutes!),
          change: figure.change == 0 ? null : w.duration(figure.change.abs()),
          trend: figure.change == 0
              ? null
              : figure.change > 0
              ? BacklitStatTrend.up
              : BacklitStatTrend.down,
          comparison: figure.change == 0 ? null : figure.beside,
          footnote: figure.change == 0 ? figure.note : null,
        ),
    ];
    return StintColumns(minWidth: 190, spacing: 20, children: pieces);
  }

  @override
  Widget hoursTable(
    BuildContext context, {
    required String label,
    required List<String> projects,
    required List<(String, List<int>)> rows,
  }) {
    final c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    String figure(int minutes) => minutes == 0 ? '–' : w.duration(minutes);
    List<Widget> row(String name, Iterable<int> minutes) => [
      Text(name),
      for (final minutes in minutes) Text(figure(minutes)),
      Text(figure(sum(minutes))),
    ];
    return BacklitTable(
      semanticLabel: label,
      columns: [
        BacklitTableColumn(label: Text(w.name), flex: 2),
        for (final project in projects)
          BacklitTableColumn(
            label: Text(c.projectName(project)),
            numeric: true,
          ),
        BacklitTableColumn(label: Text(w.total), numeric: true),
      ],
      rows: [
        for (final (who, minutes) in rows) row(c.personName(who), minutes),
        row(w.everybody, [
          for (final (i, _) in projects.indexed)
            sum([for (final (_, minutes) in rows) minutes[i]]),
        ]),
      ],
    );
  }

  @override
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  }) => _Days(label: label, names: names, minutes: minutes, today: today);

  @override
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Row(
        children: [
          Expanded(child: Text(names[now], style: text(context).name)),
          Text(
            RawWidgetsLocalizations.of(context)
                .tourStepLabel(now + 1, names.length),
            style: text(context).quiet,
          ),
        ],
      ),
      ExcludeSemantics(
        child: BacklitProgressBar(
          style: context.faint,
          value: (now + 1) / names.length,
        ),
      ),
    ],
  );

  @override
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i) =>
      BacklitThumbnail(images: pictures, index: i);

  @override
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  }) => BacklitSlideToConfirm(
    label: label,
    workingLabel: working,
    doneLabel: done,
    icon: this.sign(sign),
    onConfirm: onConfirm,
  );

  // Files.

  @override
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  }) => BacklitFileUpload(
    labelText: label,
    buttonLabel: context.words.addFiles,
    message: takesDrops ? context.words.dropFiles : hint,
    dragging: over,
    onPressed: onPressed,
  );

  @override
  Widget fileMark(BuildContext context, Attachment file) => _FileMark(file);

  @override
  Widget files(
    BuildContext context,
    List<ProjectFile> files, {
    required ProjectFile chosen,
    required ValueChanged<ProjectFile> onChosen,
  }) => _FileTree(files, chosen: chosen, onChosen: onChosen);

  // Tasks.

  @override
  Widget board(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required Widget Function(Task task) card,
  }) => _Board(
    label: label,
    columns: columns,
    canMove: canMove,
    onMove: onMove,
    onOpen: onOpen,
    card: card,
  );

  @override
  Widget lifted(BuildContext context, Widget child) => _Panel(
    lit: true,
    floats: true,
    radius: 18,
    padding: const EdgeInsets.all(16),
    child: DefaultTextStyle(style: text(context).body, child: child),
  );

  @override
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  }) {
    final theme = context.lit, c = theme.colors;
    return BacklitSurface(
      effects: theme.effects,
      face: BacklitFace(
        fill: c.raised,
        radius: 14,
        touch: 0,
        lamp: over ? const BacklitLamp(power: .5, gap: 8) : null,
        edge: over && theme.effects.light == 0 ? c.ink : null,
      ),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: text(context).heading.copyWith(color: shut ? c.inkOff : c.ink),
        ),
      ),
    );
  }

  @override
  Widget swipe(
    BuildContext context, {
    Key? key,
    required String label,
    required VoidCallback onDelete,
    required Widget child,
  }) => BacklitSwipeActions(
    key: key,
    endActions: [
      RawSwipeAction(
        label: label,
        leading: sign(StudioSign.delete),
        isDestructiveAction: true,
        onPressed: onDelete,
      ),
    ],
    child: child,
  );

  // What moves.

  @override
  Widget swap<T>(T value, RawSwapBuilder<T> builder) => BacklitSwap<T>(
    value: value,
    alignment: AlignmentDirectional.topStart,
    builder: builder,
  );

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  }) =>
      BacklitAnimatedRows<T>(items: items, keyOf: keyOf, itemBuilder: builder);

  // What opens.

  @override
  void notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  }) => showBacklitToast(
    context,
    Text(text),
    semanticLabel: text,
    actionLabel: stintText(act?.$1),
    onAction: act?.$2,
  );

  @override
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  }) async {
    T? chosen;
    await openAt(
      anchor,
      label: label,
      menu: (context, builder) => BacklitMenu(
        semanticLabel: label,
        align: RawPopoverAlign.end,
        builder: builder,
        entries: [
          for (final choice in choices)
            BacklitMenuEntry(
              label: choice.label,
              // The words say it.
              leading: switch (choice.leading) {
                final leading? => ExcludeSemantics(child: leading),
                null => null,
              },
              checked: choice.chosen ? true : null,
              isDestructiveAction: choice.danger,
              onPressed: () => chosen = choice.value,
            ),
        ],
      ),
    );
    return chosen;
  }

  @override
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  }) => _raise<T>(
    context,
    title: title,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: builder(context),
    ),
  );

  @override
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  }) => showBacklitDialog<T>(
    context: context,
    builder: (dialog) => BacklitDialog(
      title: Text(title),
      content: stintText(message),
      actions: [
        for (final (value, label, act) in answers.reversed)
          button(context, label, () => Navigator.pop(dialog, value), act: act),
      ],
    ),
  );

  @override
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  ) => showBacklitImageViewer(context, images: pictures, initialIndex: first);

  @override
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  }) {
    final c = context.crew.c;
    showBacklitDialog<void>(
      context: context,
      builder: (_) =>
          _Viewer(c: c, files: files, start: first, onRemove: onRemove),
    );
  }
}
