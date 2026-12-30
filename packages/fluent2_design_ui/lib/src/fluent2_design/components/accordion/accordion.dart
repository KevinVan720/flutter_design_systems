import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// The size of an accordion's headers.
enum Fluent2AccordionSize {
  /// 32 tall, with small text.
  small,

  /// 44 tall, the default.
  medium,

  /// 44 tall, with larger text.
  large,

  /// 44 tall, with the largest text.
  extraLarge,
}

/// Where the arrow of a header is.
enum Fluent2ExpandIconPosition {
  /// At the start, the default.
  start,

  /// At the end.
  end,
}

/// A section of a [Fluent2Accordion].
///
/// ```dart
/// Fluent2AccordionItem(value: 'agenda', title: 'Agenda', icon: Fluent2Icon(Fluent2Icons.textBulletListLtr), child: Text('Roadmap review, then Q&A'))
/// ```
@immutable
class Fluent2AccordionItem {
  /// A section with [title] and [child].
  const Fluent2AccordionItem({
    this.titleWidget,
    required this.value,
    required this.title,
    required this.child,
    this.icon,
    this.enabled = true,
  });

  /// The value that identifies the section.
  final Object value;

  /// The title.
  final String title;

  /// Shown instead of [title], which still names it for a screen reader.
  final Widget? titleWidget;

  /// The content, shown while the section is open.
  final Widget child;

  /// An icon before [title].
  final Widget? icon;

  /// Whether it can be opened and closed.
  final bool enabled;
}

/// Sections that open and close under their titles, such as questions with
/// their answers.
///
/// The accordion remembers what is open, from [initiallyExpanded] on. To keep
/// that yourself, set [expanded] and change it in [onExpansionChanged].
///
/// ```dart
/// Fluent2Accordion(items: [Fluent2AccordionItem(value: 'agenda', title: 'Agenda', child: Text('Roadmap review')), Fluent2AccordionItem(value: 'notes', title: 'Notes', child: Text('Shared after the call'))], initiallyExpanded: const {'agenda'})
/// ```
class Fluent2Accordion extends StatefulWidget {
  /// An accordion with [items].
  const Fluent2Accordion({
    required this.items,
    this.multiple = false,
    this.collapsible = true,
    this.expanded,
    this.initiallyExpanded = const <Object>{},
    this.onExpansionChanged,
    this.size = Fluent2AccordionSize.medium,
    this.expandIconPosition = Fluent2ExpandIconPosition.start,
    this.headingLevel,
    this.style,
    super.key,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The sections, in order.
  final List<Fluent2AccordionItem> items;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the last open section can be closed too.
  final bool collapsible;

  /// The values of the open sections; when null, the accordion remembers them
  /// itself.
  final Set<Object>? expanded;

  /// The values of the sections that are open at first, without [expanded].
  final Set<Object> initiallyExpanded;

  /// Called with the value of the pressed section and whether it is now open.
  final void Function(Object value, bool open)? onExpansionChanged;

  /// The size of the headers.
  final Fluent2AccordionSize size;

  /// Where the arrow is.
  final Fluent2ExpandIconPosition expandIconPosition;

  /// The heading level of the titles for a screen reader, from 1 to 6; none
  /// when null.
  final int? headingLevel;

  /// Its style, over [Fluent2ComponentThemes.accordion], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2Accordion> createState() => _Fluent2AccordionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2AccordionItem>('items', items))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      )
      ..add(IterableProperty<Object>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<Object>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Object>{},
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(Object value, bool open)?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        EnumProperty<Fluent2AccordionSize>(
          'size',
          size,
          defaultValue: Fluent2AccordionSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2ExpandIconPosition>(
          'expandIconPosition',
          expandIconPosition,
          defaultValue: Fluent2ExpandIconPosition.start,
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _Fluent2AccordionState extends State<Fluent2Accordion> {
  late Set<Object> _open = {...widget.initiallyExpanded};

  Set<Object> get _current => widget.expanded ?? _open;

  // The accordion's next open set: the section whose state turned is told.
  void _changed(Set<Object> next) {
    final before = _current;
    final opened = next.difference(before);
    final shut = before.difference(next);
    if (widget.expanded == null) setState(() => _open = {...next});
    final told = widget.onExpansionChanged;
    if (told == null) return;
    if (opened.isNotEmpty) {
      told(opened.first, true);
    } else if (shut.isNotEmpty) {
      told(shut.first, false);
    }
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.accordion],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => RawAccordion<Object>(
    expanded: _current,
    onExpansionChanged: _changed,
    multiple: widget.multiple,
    collapsible: widget.collapsible,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in widget.items)
          _Section(
            item: item,
            size: widget.size,
            position: widget.expandIconPosition,
            headingLevel: widget.headingLevel,
          ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.item,
    required this.size,
    required this.position,
    required this.headingLevel,
  });

  final Fluent2AccordionItem item;
  final Fluent2AccordionSize size;
  final Fluent2ExpandIconPosition position;
  final int? headingLevel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final motion = Fluent2Motion.on(context)
        ? RawMotion.timed(
            duration: t.motion.normal,
            curve: t.motion.decelerateMid,
          )
        : RawMotion.none;
    return RawDisclosure(
      value: item.value,
      enabled: item.enabled,
      heading: true,
      headingLevel: headingLevel,
      regionLabel: item.title,
      motion: motion,
      headerBuilder: (context, details) =>
          _header(context, details.isExpanded, details.toggle),
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, panel) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: panel,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: t.spacing.m),
            child: DefaultTextStyle.merge(
              style: t.body1.c(t.textPrimary),
              child: item.child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool open, VoidCallback? onTap) {
    final t = context.fluent2Theme;
    final atEnd = position == Fluent2ExpandIconPosition.end;
    // Fluent's header: at least 44 tall, a small one 32, under a finger too
    // (the floor where an app raises it past them).
    final height = Fluent2Layout.controlExtent(
      context,
      size == Fluent2AccordionSize.small ? 32 : 44,
    );
    final type = switch (size) {
      Fluent2AccordionSize.small => t.caption1,
      Fluent2AccordionSize.medium => t.body1,
      Fluent2AccordionSize.large => t.body2,
      Fluent2AccordionSize.extraLarge => t.subtitle1.regular,
    };
    // Fluent turns ChevronRight: at the start 0 shut and 90 open; at the
    // end 90 shut and -90 open. Right to left the glyph is mirrored (it
    // points the reading way), so it turns the other way to point down and
    // up as it does left to right.
    final way = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final turns = way * (atEnd ? (open ? -0.25 : 0.25) : (open ? 0.25 : 0.0));
    final duration = Fluent2Motion.on(context)
        ? t.motion.normal
        : Duration.zero;
    return Fluent2Pressable(
      onPressed: onTap,
      semanticLabel: item.title,
      builder: (context, states) {
        final press = states.press;
        final ink = press == Fluent2Press.disabled
            ? t.textDisabled
            : t.textPrimary;
        final chevron = AnimatedRotation(
          turns: turns,
          duration: duration,
          curve: t.motion.easyEaseMax,
          child: Icon(
            Fluent2Icons.chevronRight,
            size: Fluent2IconSize.i20,
            color: ink,
          ),
        );
        return Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsetsDirectional.only(
            start: atEnd && item.icon == null ? t.spacing.m : t.spacing.mNudge,
            end: atEnd ? t.spacing.mNudge : t.spacing.m,
          ),
          decoration: BoxDecoration(
            color: t.colors.transparentBackground,
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          child: Row(
            children: [
              if (!atEnd)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: t.spacing.s),
                  child: chevron,
                ),
              if (item.icon != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: t.spacing.s),
                  child: fluent2IconSlot(
                    item.icon!,
                    size: Fluent2IconSize.i20,
                    color: ink,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
                  child: fluent2Text(
                    item.titleWidget ?? Text(item.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.c(ink),
                  ),
                ),
              ),
              if (atEnd)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: t.spacing.s),
                  child: chevron,
                ),
            ],
          ),
        );
      },
    );
  }
}
