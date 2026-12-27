part of '../stint_frosted.dart';

// Today: what waits for an answer and who is at work, people and agents in one
// list; beside them the running timer in the tracked project's hue, and the
// day's plan.

/// The gap after the leading slot every Today list stands on.
const double _slotGap = 12;

/// The leading slot's width, grown with the text as the marks in it are.
double _slotOf(BuildContext context) =>
    32 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 2);

const double _columnGap = 20;

extension _Today on _WorkspaceState {
  /// The day: what waits for Maya and who is at work, beside her own timer
  /// and her plan.
  Widget today() {
    final phone = context.isPhone;
    return page(
      w.greeting,
      data(
        () => LayoutBuilder(
          builder: (_, box) {
            final gap = phone ? 14.0 : _columnGap;
            // A phone's tour points at the first question: with all of them
            // the tile is higher than the screen.
            final needs = phone
                ? _NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const _NeedsYou());
            final timer = KeyedSubtree(key: timerSpot, child: _timerTile());
            final plan = KeyedSubtree(key: planSpot, child: _planTile());
            Widget stack(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: children,
            );
            if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
                840) {
              return stack([
                if (phone)
                  KeyedSubtree(
                    key: commandSpot,
                    child: FrostedSearchLink(
                      hintText: w.searchOrAsk,
                      onPressed: commands,
                    ),
                  ),
                needs,
                timer,
                plan,
                const _AtWorkNow(),
              ]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(flex: 7, child: stack([needs, const _AtWorkNow()])),
                Expanded(flex: 5, child: stack([timer, plan])),
              ],
            );
          },
        ),
      ),
      caption: '${w.today}${w.dot}${w.shortDate(studyToday)}',
      actions: [
        // A phone's bar has no place for New and for Settings.
        if (phone) ...[
          Builder(
            builder: (anchor) => _IconAct(
              icon: LucideIcons.plus,
              label: w.startNew,
              act: () => startNew(anchor),
            ),
          ),
          _IconAct(
            icon: LucideIcons.settings,
            label: w.settings,
            act: () => go(Place.settings),
          ),
        ] else if (!beside)
          KeyedSubtree(key: commandSpot, child: command),
      ],
    );
  }

  // The timer: the reading in a well, the task under it, the two acts filling
  // the tile's width. Beside the week the task takes the slack, so the acts
  // stand on the tile's foot with the week's days.
  Widget _timerTile() {
    final t = glass, type = t.textTheme, ink = t.colorScheme;
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final hue = t.hue(projectIndex(task?.project ?? projects.first.id));
    final choices = c.openTasks
        .where((item) => item.id != timer?.taskId)
        .toList();
    void pick() => FrostedCommand.show(
      context,
      hintText: w.search,
      commands: [
        for (final item in choices)
          RawCommand(
            label: w.text(item.title),
            group: c.projectName(item.project),
            onPressed: () => c.track(item.id),
          ),
      ],
    );
    // Stopped, the next task waits in a picker beside the act that starts it:
    // the one the reader chose, else the plan's first open task.
    final byId = {for (final item in choices) item.id: item};
    final next =
        byId[queued] ??
        c.todayTasks
            .where((t) => !t.done && byId.containsKey(t.id))
            .firstOrNull ??
        choices.firstOrNull;
    final trackedToday = c.dailyMinutes(
      mondayOf(studyToday),
    )[studyToday.weekday - 1];
    final motion = FrostedMotion.of(context);

    Widget reading(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (ctx, box) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              key: const ValueKey('today-timer-digits'),
              textDirection: TextDirection.ltr,
              style: type.displayLarge.tabular.copyWith(
                letterSpacing: 0,
                fontSize:
                    (box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) * .15)
                        .clamp(44.0, 68.0),
                height: 1.1,
                color: active ? ink.textPrimary : ink.textTertiary,
              ),
            ),
          ),
        ),
      );
    }

    final readout = _Well(
      key: const ValueKey('today-timer-well'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 8,
            children: [
              // The live dot: the tracked project's hue while the clock runs,
              // fading to a quiet dot when it stops.
              SizedBox.square(
                key: const ValueKey('today-timer-lamp'),
                dimension: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const CircleBorder(),
                        color: ink.textTertiary.withValues(alpha: .5),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: active ? 1 : 0,
                      duration: motion.base,
                      curve: motion.curve,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const CircleBorder(),
                          gradient: hue.band,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  active ? w.runningTimer : w.stoppedTimer,
                  key: const ValueKey('today-timer-label'),
                  style: type.labelMedium.copyWith(
                    color: active ? hue.foreground : ink.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          timer == null
              ? reading(c.repository.now())
              : StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(seconds: 1)),
                  initialData: c.repository.now(),
                  builder: (_, snapshot) => reading(snapshot.data!),
                ),
          Text(
            timer == null ? w.notTracking : w.since(timer.start),
            style: type.bodySmall,
          ),
        ],
      ),
    );

    final about = AnimatedSwitcher(
      duration: motion.base,
      switchInCurve: motion.curve,
      switchOutCurve: motion.curve,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      // Running, the task and the time it has taken against its estimate.
      // Stopped, the picker names what to do; the line speaks only when
      // there is nothing to start.
      child: active
          ? Column(
              key: ValueKey(task.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: _slotGap,
                  children: [
                    projectMark(task.project),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.text(task.title),
                            key: const ValueKey('today-timer-title'),
                            style: type.titleLarge,
                          ),
                          Text(
                            c.projectName(task.project),
                            style: type.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(minutes: 1)),
                  initialData: c.repository.now(),
                  builder: (_, time) => switch (c.estimateAt(time.data!)) {
                    final spent? => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        FrostedLinearProgressIndicator(
                          label: w.againstEstimate,
                          value: (spent.spent / spent.estimate).clamp(0.0, 1.0),
                          valueLabel: w.spentOfEstimate(
                            spent.spent,
                            spent.estimate,
                          ),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            w.spentOfEstimate(spent.spent, spent.estimate),
                            style: type.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    null => const SizedBox.shrink(),
                  },
                ),
              ],
            )
          // Stopped, the tile keeps the day's count where the task stood.
          : Row(
              key: const ValueKey('stopped'),
              spacing: _slotGap,
              children: [
                const FrostedIconMark(
                  Icon(LucideIcons.timer),
                  size: FrostedMarkSize.small,
                  quiet: true,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.today, style: type.labelMedium),
                      Text(
                        w.duration(trackedToday),
                        style: type.titleLarge.tabular,
                      ),
                      if (choices.isEmpty)
                        Text(w.noTimerTasks, style: type.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
    );
    final acts = <Widget>[
      if (active) ...[
        FrostedButton(
          key: const ValueKey('today-action-first'),
          icon: Icon(LucideIcons.square),
          expand: true,
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        ),
        FrostedButton.glass(
          key: const ValueKey('today-action-last'),
          icon: Icon(LucideIcons.arrowLeftRight),
          expand: true,
          // A pane of light glass beside the ink act: its lit hairline
          // draws the whole capsule, so the two keys read one width.
          style: FrostedStyle(
            sideColor: WidgetStatePropertyAll(t.glass.wellEdge),
          ),
          onPressed: choices.isEmpty ? null : pick,
          child: Text(w.switchTask),
        ),
      ] else ...[
        // Choosing is glass: the picker is a field's well beside the ink act.
        if (next != null)
          FrostedCombobox<String>(
            key: const ValueKey('today-timer-choice'),
            labelText: w.chooseTask,
            options: [for (final item in choices) item.id],
            displayStringForOption: (id) => w.text(byId[id]!.title),
            value: next.id,
            requireSelection: true,
            onSelected: queue,
          ),
        FrostedButton(
          key: const ValueKey('today-action-last'),
          icon: Icon(LucideIcons.play),
          expand: true,
          onPressed: next == null ? null : () => c.track(next.id),
          child: Text(w.startTimer),
        ),
      ],
    ];
    final buttons = LayoutBuilder(
      builder: (ctx, box) {
        final Widget row;
        if (acts.length == 1) {
          row = acts.single;
        } else if (active) {
          // Stop and Switch share the line as the look's own row of acts
          // does: a key's word and glyph may take its inset down to the
          // face's floor, still centred, and the two stack only when a word
          // would not stand whole in its half. Guessed from the label's
          // type with the whole inset, the rule sat within two pixels of a
          // 390 phone's half, and the palettes' tracking (0 to 0.2 a
          // letter) tipped it: opal side by side, the other five stacked.
          row = StintPair(
            first: _WholeWords(child: acts.first),
            second: _WholeWords(child: acts.last),
            spacing: 10,
          );
        } else if ((box.maxWidth - 10) / 2 <
                TextPainter.computeWidth(
                      text: TextSpan(
                        text: w.startTimer,
                        style: type.labelLarge,
                      ),
                      textDirection: Directionality.of(ctx),
                      textScaler: MediaQuery.textScalerOf(ctx),
                    ) +
                    72 ||
            // The picker holds a task's title: under 200 it would hold a
            // fragment, so it takes the row and the act goes under it.
            (!active && (box.maxWidth - 10) / 2 < 200)) {
          row = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: acts,
          );
        } else {
          // The picker's name stands over its well, so the well and the act
          // share a foot.
          row = Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 10,
            children: [for (final act in acts) Expanded(child: act)],
          );
        }
        // The acts change places in a cross-fade.
        return AnimatedSwitcher(
          duration: motion.base,
          switchInCurve: motion.curve,
          switchOutCurve: motion.curve,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.bottomStart,
            children: [...previous, ?current],
          ),
          child: KeyedSubtree(key: ValueKey(active), child: row),
        );
      },
    );
    return FrostedCard.record(
      key: const ValueKey('today-timer-card'),
      hue: hue,
      child: _Fill(spacing: 18, grow: 1, children: [readout, about, buttons]),
    );
  }

  Widget _tile(String key, String title, Widget body, {Widget? end}) =>
      FrostedCard(
        key: ValueKey(key),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(child: FrostedCardHeader(Text(title))),
                ?end,
              ],
            ),
            body,
          ],
        ),
      );

  Widget _planTile() {
    final tasks = c.todayTasks;
    final done = tasks.where((t) => t.done).length;
    return _tile(
      'today-plan-face',
      w.todaysPlan,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tasks.isEmpty)
            _Line(
              lead: FrostedIconMark(
                Icon(LucideIcons.calendarCheck),
                size: FrostedMarkSize.small,
                quiet: true,
              ),
              title: w.noTasksToday,
            )
          else
            // The plan in Maya's order: a row moves by its grip, a long press
            // anywhere on it, or Alt and an arrow. Tab walks the whole list
            // before the row under it.
            FocusTraversalGroup(
              key: const ValueKey('today-plan'),
              child: StintGripList(
                builder: (row) => FrostedReorderableListView<Task>(
                  items: tasks,
                  shrinkWrap: true,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task) => row(
                    (beside) => _Line(
                      beside: beside,
                      key: ValueKey('plan-${task.id}'),
                      lead: KeyedSubtree(
                        key: ValueKey('today-plan-lead-${task.id}'),
                        child: projectMark(task.project),
                      ),
                      title: w.text(task.title),
                      meta: c.projectName(task.project),
                      // The task the timer runs on says so as the timer does: its
                      // live dot in the project's hue, and the words in its ink.
                      live: c.data.timer?.taskId == task.id
                          ? _LiveMark(
                              key: const ValueKey('today-plan-running'),
                              hue: context.frostedTheme.hue(
                                projectIndex(task.project),
                              ),
                              label: w.runningTimer,
                            )
                          : null,
                      spoken: c.data.timer?.taskId == task.id
                          ? w.runningTimer
                          : null,
                      done: task.done,
                      checked: task.done,
                      onPressed: () =>
                          c.changeTasks([task.id], done: !task.done),
                    ),
                  ),
                ),
              ),
            ),
          _Line(
            key: const ValueKey('today-plan-all'),
            lead: FrostedIconMark(
              Icon(LucideIcons.listChecks),
              key: const ValueKey('today-plan-lead-all'),
              size: FrostedMarkSize.small,
              quiet: true,
            ),
            title: w.viewTasks,
            meta: tasks.isEmpty ? null : w.progress(done, tasks.length),
            end: SizedBox(
              width: FrostedChromeMetrics.check,
              child: Icon(
                LucideIcons.chevronRightDir,
                size: 18,
                color: glass.colorScheme.textSecondary,
              ),
            ),
            onPressed: () => go(Place.tasks),
          ),
        ],
      ),
    );
  }
}

/// A column whose [grow] child takes the height left when the column is
/// given a height, and stands at its own height when it isn't.
class _Fill extends StatelessWidget {
  const _Fill({required this.children, required this.grow, this.spacing = 0});
  final List<Widget> children;
  final int grow;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: box.hasBoundedHeight ? MainAxisSize.max : MainAxisSize.min,
      spacing: spacing,
      children: [
        for (final (i, child) in children.indexed)
          i == grow
              ? Flexible(
                  flex: box.hasBoundedHeight ? 1 : 0,
                  fit: FlexFit.tight,
                  child: child,
                )
              : child,
      ],
    ),
  );
}

/// One Today row: its mark centred in the leading slot, its words on the
/// title edge after it, an optional end. With [onPressed] the whole row is
/// one target; with [checked] it is a check row, its check at the end as the
/// look's check rows keep it.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.lead,
    required this.title,
    this.meta,
    this.end,
    this.live,
    this.spoken,
    this.onPressed,
    this.checked,
    this.done = false,
    this.beside,
  });
  final Widget lead;
  final String title;
  final String? meta;
  final Widget? end;

  /// A mark set after [meta] on its line, folding under it when the line is
  /// full: the timer's dot and words on the task it runs on.
  final Widget? live;

  /// What [end] or [live] says to a screen reader, after the words.
  final String? spoken;

  /// In a list moved by grips, the width the list keeps beside the row: its
  /// fill runs over it, under the grip.
  final double? beside;
  final VoidCallback? onPressed;
  final bool? checked;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme, ink = t.colorScheme;
    final motion = FrostedMotion.of(context);
    final checked = this.checked;
    // The list's own inset before its rows, and the grip at their end.
    final reach = beside == null
        ? null
        : EdgeInsetsDirectional.only(
            start: FrostedSpacing.s14,
            end: beside! - FrostedSpacing.s14,
          );
    final Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          reach?.start ?? 0,
          8,
          reach?.end ?? 0,
          8,
        ),
        child: Row(
          children: [
            SizedBox(
              width: _slotOf(context),
              child: Center(child: lead),
            ),
            const SizedBox(width: _slotGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: motion.base,
                    curve: motion.curve,
                    style: t.textTheme.titleMedium.copyWith(
                      color: done ? ink.textSecondary : ink.textPrimary,
                      decoration: done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: ink.textSecondary,
                    ),
                    child: Text(title),
                  ),
                  if (meta != null && live != null)
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(meta!, style: t.textTheme.bodyMedium),
                        live!,
                      ],
                    )
                  else if (meta != null)
                    Text(meta!, style: t.textTheme.bodyMedium),
                ],
              ),
            ),
            if (end != null) ...[const SizedBox(width: 12), end!],
            if (checked != null) ...[
              const SizedBox(width: 12),
              // The check is the row's picture: the row is the control.
              // The kit stands the disc on the start of its target; the
              // picture keeps the disc alone so the end column shares a
              // centre with the row that opens the list.
              SizedBox.square(
                dimension: FrostedChromeMetrics.check,
                child: OverflowBox(
                  maxWidth: 64,
                  maxHeight: 64,
                  alignment: AlignmentDirectional.centerStart,
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: FrostedCheckbox(
                          value: checked,
                          semanticLabel: title,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (onPressed == null) return MergeSemantics(child: row);
    final pressable = FrostedPressable(
      onPressed: onPressed,
      role: checked == null ? FrostedPressRole.link : FrostedPressRole.control,
      checked: checked,
      semanticLabel: [title, ?meta, ?spoken].join(context.words.listSeparator),
      // In a list the fill is the row's own pane, corner for corner.
      radius: reach == null ? FrostedCorners.r10 : FrostedCorners.r12,
      ringInsets: reach == null
          ? const EdgeInsets.symmetric(horizontal: -8)
          : EdgeInsets.zero,
      ringInside: true,
      child: row,
    );
    return reach == null ? pressable : StintRow(reach: reach, row: pressable);
  }
}

/// The timer's live dot and words, as the readout's header draws them, set on
/// a plan row's second line.
class _LiveMark extends StatelessWidget {
  const _LiveMark({super.key, required this.hue, required this.label});
  final FrostedHue hue;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: SizedBox.square(
                dimension: 8,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    gradient: hue.band,
                  ),
                ),
              ),
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      // The meta line's own size and weight, in the project's ink: the words
      // stand level with the project's name, in light and dark mode.
      style: t.textTheme.bodyMedium.copyWith(color: hue.foreground),
    );
  }
}

/// A figure's well: the look's recessed glass pressed into its card, a step
/// darker than it with a shade along its top inside edge. No rim of its own:
/// a well is cut into the card, not a pane laid on it.
class _Well extends StatelessWidget {
  const _Well({super.key, required this.padding, required this.child});
  final EdgeInsets padding;
  final Widget child;
  @override
  Widget build(BuildContext context) => FrostedSurface(
    material: FrostedMaterial.well,
    borderRadius: BorderRadius.circular(FrostedCorners.r14),
    padding: padding,
    child: child,
  );
}

/// Hands a [StintPair] its key's least width with the words whole: the
/// word and glyph and the face's floor either side, the inset spilled (a
/// [FrostedButton]'s least intrinsic width), so the pair sets the keys side
/// by side wherever the look's own row of acts would.
class _WholeWords extends SingleChildRenderObjectWidget {
  const _WholeWords({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeWords();
}

class _RenderWholeWords extends RenderProxyBox {
  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height);
}

/// The questions nobody has answered, each to be answered on the spot.
class _NeedsYou extends StatelessWidget {
  const _NeedsYou({this.spot});

  /// Put on the first question, or on the line that says there is none.
  final GlobalKey? spot;

  @override
  Widget build(BuildContext context) {
    final needs = context.crew.needs, w = context.words;
    return _Section(
      title: w.needsYou,
      trailing: needs.isEmpty
          ? null
          : FrostedCounter.number(
              needs.length,
              format: w.number,
              textStyle: context.type.bodyLarge.copyWith(
                color: context.ink.textSecondary,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostedAnimatedRows<Need>(
            items: needs,
            keyOf: (need) => need.id,
            itemBuilder: (context, need) => KeyedSubtree(
              key: need.id == needs.firstOrNull?.id ? spot : null,
              child: _NeedRow(
                need,
                first: needs.isEmpty || needs.first.id == need.id,
                last: needs.isEmpty || needs.last.id == need.id,
              ),
            ),
          ),
          if (needs.isEmpty)
            Padding(
              key: spot,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: _Settled(w.nothingNeedsYou),
            ),
        ],
      ),
    );
  }
}

/// What an agent asks, in its words or by the task it came back with.
String _askOf(StintWords w, Need need) => switch (need) {
  TaskNeed(:final task) => w.text(task.title),
  CardNeed(:final message) => w.questionOn(message.card!),
};

class _NeedRow extends StatelessWidget {
  const _NeedRow(this.need, {required this.first, required this.last});
  final Need need;
  final bool first, last;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words;
    final need = this.need, phone = context.isPhone;
    final talk = switch (need) {
      CardNeed(:final talk) => talk,
      TaskNeed(:final task) => crew.roomOf(task.project),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first) const _Hairline(),
        Padding(
          padding: EdgeInsets.only(top: first ? 10 : 16, bottom: last ? 2 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  _Face(need.agent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(_askOf(w, need), style: context.type.titleMedium),
                        _Facts([
                          crew.shortName(need.agent),
                          // A chat is called by the agent's own name.
                          if (talk.isRoom) crew.titleOf(talk),
                          crew.stamp(need.at),
                        ]),
                      ],
                    ),
                  ),
                  FrostedTooltip(
                    message: w.openTheTalk,
                    child: FrostedIconButton(
                      const Icon(LucideIcons.messagesSquare),
                      size: FrostedIconButtonSize.small,
                      semanticLabel: w.openTheTalkIn(crew.titleOf(talk)),
                      onPressed: () => switch (talk.project) {
                        final project? => context.host.openRoom(project),
                        null => context.host.openTalk(talk.id),
                      },
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: phone ? 0 : 48,
                  top: 14,
                ),
                child: _NeedBody(need),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The question itself with its answers: a card from a talk, or what an agent
/// came back with.
class _NeedBody extends StatelessWidget {
  const _NeedBody(this.need, {this.onDone});
  final Need need;

  /// Called once a task was accepted.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => switch (need) {
    CardNeed(:final message) => _MessageCard(message, bare: true),
    TaskNeed(:final task) => Builder(
      builder: (context) {
        final crew = context.crew, w = context.words;
        final outcome = crew.outcomeOf(task);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(w.text(outcome.words), style: context.type.bodyLarge),
            FrostedButton(
              size: FrostedButtonSize.small,
              onPressed: () {
                crew.accept(task);
                FrostedToast.show(
                  context,
                  Text(w.text(outcome.done)),
                  actionLabel: Text(w.undo),
                  onAction: () => crew.reopen(task),
                );
                onDone?.call();
              },
              child: Text(w.text(outcome.button)),
            ),
          ],
        );
      },
    ),
  };
}

/// Everybody at work right now, people and agents in one list; a press opens
/// what they are at.
class _AtWorkNow extends StatelessWidget {
  const _AtWorkNow();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, now = crew.atWork;
    return _Section(
      title: w.atWorkNow,
      child: FrostedAnimatedRows<AtWork>(
        items: now,
        keyOf: (n) => n.who,
        itemBuilder: (context, n) {
          final task = c.data.tasks.where((t) => t.id == n.task).firstOrNull;
          // Deleted, it has no row to leave with.
          if (task == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: FrostedPressable(
              radius: FrostedCorners.r12,
              ringInsets: const EdgeInsets.symmetric(
                horizontal: -8,
                vertical: -5,
              ),
              ringInside: true,
              role: FrostedPressRole.link,
              semanticLabel: w.said(
                c.personName(n.who),
                [
                  w.text(task.title),
                  c.projectName(task.project),
                ].join(w.listSeparator),
              ),
              onPressed: () => context.host.open(task),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  _Face(n.who),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(w.text(task.title), style: context.rowStyle),
                        _Facts([
                          crew.shortName(n.who),
                          c.projectName(task.project),
                          if (n.of case final of?) w.countOf(n.done!, of),
                        ]),
                        if (n.of case final of?)
                          Padding(
                            padding: const EdgeInsets.only(top: 7, bottom: 3),
                            child: FrostedMeter(
                              n.done! / of,
                              size: FrostedMeterSize.small,
                              hue: _hueOf(context, n.who),
                              label: w.text(task.title),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: crew.seconds,
                    builder: (context, _, _) => Text(
                      w.duration(
                        math.max(1, crew.now.difference(n.since).inMinutes),
                      ),
                      style: context.type.bodySmall.tabular,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
