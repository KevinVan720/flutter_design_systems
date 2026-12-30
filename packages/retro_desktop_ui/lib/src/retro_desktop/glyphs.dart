import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// Retro Desktop's icons, from the package lucide_icons_flutter.
abstract final class RetroDesktopGlyphs {
  /// The icon for each [RawGlyph].
  static const Map<RawGlyph, IconData> byRole = {
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.circleX,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    // A list's reorder grip: three bars, as the period's lists drew it.
    RawGlyph.dragHandle: LucideIcons.menu,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.hourglass,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  };

  /// The icons as [RetroDesktopThemeData.glyphs] takes them.
  ///
  /// ```dart
  /// RetroDesktopThemeData.classic().copyWith(glyphs: RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons(byRole);

  /// A folder.
  static const IconData folder = LucideIcons.folder;

  /// A plus.
  static const IconData add = LucideIcons.plus;

  /// An alarm clock.
  static const IconData alarmClock = LucideIcons.alarmClock;

  /// An arrow to the left.
  static const IconData arrowLeft = LucideIcons.arrowLeft;

  /// An arrow to the right.
  static const IconData arrowRight = LucideIcons.arrowRight;

  /// An arrow back, for a back button.
  static const IconData back = LucideIcons.arrowLeft;

  /// A bell.
  static const IconData bell = LucideIcons.bell;

  /// An open book.
  static const IconData book = LucideIcons.bookOpen;

  /// A calendar.
  static const IconData calendar = LucideIcons.calendar;

  /// A calendar with its days.
  static const IconData calendarDays = LucideIcons.calendarDays;

  /// A camera.
  static const IconData camera = LucideIcons.camera;

  /// A check mark.
  static const IconData check = LucideIcons.check;

  /// A chevron that points down.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// A chevron that points left.
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// A chevron that points right.
  static const IconData chevronRight = LucideIcons.chevronRight;

  /// A chevron that points up.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// An exclamation mark in a circle.
  static const IconData circleAlert = LucideIcons.circleAlert;

  /// A check mark in a circle.
  static const IconData circleCheck = LucideIcons.circleCheck;

  /// A cross in a circle, for emptying a field.
  static const IconData clear = LucideIcons.circleX;

  /// A clock.
  static const IconData clock = LucideIcons.clock;

  /// A cross, for closing.
  static const IconData close = LucideIcons.x;

  /// A cloud.
  static const IconData cloud = LucideIcons.cloud;

  /// A cloud with a check mark, for what is synced.
  static const IconData cloudCheck = LucideIcons.cloudCheck;

  /// A cloud with rain.
  static const IconData cloudRain = LucideIcons.cloudRain;

  /// A chevron that points up, for closing a section.
  static const IconData collapse = LucideIcons.chevronUp;

  /// A contact card.
  static const IconData contacts = LucideIcons.contact;

  /// An exclamation mark in an octagon, for danger.
  static const IconData danger = LucideIcons.octagonAlert;

  /// A waste bin, for deleting.
  static const IconData delete = LucideIcons.trash2;

  /// A computer and a phone.
  static const IconData devices = LucideIcons.monitorSmartphone;

  /// An envelope.
  static const IconData email = LucideIcons.mail;

  /// A chevron that points down, for opening a section.
  static const IconData expand = LucideIcons.chevronDown;

  /// An arrow out of a box, for a link out of the app.
  static const IconData external = LucideIcons.externalLink;

  /// An eye.
  static const IconData eye = LucideIcons.eye;

  /// An eye with a line through it.
  static const IconData eyeOff = LucideIcons.eyeOff;

  /// A page with text.
  static const IconData fileText = LucideIcons.fileText;

  /// A chevron forward.
  static const IconData forward = LucideIcons.chevronRight;

  /// A hammer.
  static const IconData hammer = LucideIcons.hammer;

  /// An eye with a line through it, for hiding a password.
  static const IconData hide = LucideIcons.eyeOff;

  /// An hourglass.
  static const IconData hourglass = LucideIcons.hourglass;

  /// An inbox.
  static const IconData inbox = LucideIcons.inbox;

  /// An "i" in a circle, for information.
  static const IconData info = LucideIcons.info;

  /// A key.
  static const IconData key = LucideIcons.keyRound;

  /// A list with check marks.
  static const IconData listChecks = LucideIcons.listChecks;

  /// A pin on a map.
  static const IconData location = LucideIcons.mapPin;

  /// A lock.
  static const IconData lock = LucideIcons.lock;

  /// Three lines, for a menu.
  static const IconData menu = LucideIcons.menu;

  /// A microphone.
  static const IconData microphone = LucideIcons.mic;

  /// A minus.
  static const IconData minus = LucideIcons.minus;

  /// Three dots, for more actions.
  static const IconData more = LucideIcons.ellipsis;

  /// A notebook.
  static const IconData notebook = LucideIcons.notebook;

  /// A bell, for notifications.
  static const IconData notifications = LucideIcons.bell;

  /// A double chevron to the right, for opening.
  static const IconData open = LucideIcons.chevronsRight;

  /// An hourglass, for what is waiting.
  static const IconData pending = LucideIcons.hourglass;

  /// A person.
  static const IconData person = LucideIcons.user;

  /// A phone.
  static const IconData phone = LucideIcons.phone;

  /// A pile of pictures.
  static const IconData photos = LucideIcons.images;

  /// A plus.
  static const IconData plus = LucideIcons.plus;

  /// Two arrows in a circle, for refreshing.
  static const IconData refresh = LucideIcons.refreshCw;

  /// A minus, for removing.
  static const IconData remove = LucideIcons.minus;

  /// A magnifying glass, for searching.
  static const IconData search = LucideIcons.search;

  /// A paper plane, for sending.
  static const IconData send = LucideIcons.send;

  /// A cogwheel, for settings.
  static const IconData settings = LucideIcons.settings;

  /// Three points with lines between them, for sharing.
  static const IconData share = LucideIcons.share2;

  /// An eye, for showing a password.
  static const IconData show = LucideIcons.eye;

  /// A door with an arrow, for signing out; it is mirrored from right to left.
  static const IconData signOut = LucideIcons.logOutDir;

  /// A check mark in a circle, for success.
  static const IconData success = LucideIcons.circleCheck;

  /// A sunrise.
  static const IconData sunrise = LucideIcons.sunrise;

  /// A tag.
  static const IconData tag = LucideIcons.tag;

  /// A clock, for a time.
  static const IconData time = LucideIcons.clock;

  /// An exclamation mark in a triangle.
  static const IconData triangleAlert = LucideIcons.triangleAlert;

  /// An arrow up from a line, for uploading.
  static const IconData upload = LucideIcons.upload;

  /// A person, for a user.
  static const IconData user = LucideIcons.user;

  /// A check mark in a badge, for what is verified.
  static const IconData verified = LucideIcons.badgeCheck;

  /// An exclamation mark in a triangle, for a warning.
  static const IconData warning = LucideIcons.triangleAlert;

  /// Wind.
  static const IconData wind = LucideIcons.wind;

  /// A cross.
  static const IconData x = LucideIcons.x;
}

/// An icon that the theme can replace, such as the one of a back button.
///
/// For any other icon, use Flutter's `Icon`.
///
/// ```dart
/// RetroDesktopGlyph(RawGlyph.close)
/// ```
class RetroDesktopGlyph extends StatelessWidget {
  /// The icon for [role].
  const RetroDesktopGlyph(this.role, {super.key, this.size, this.color});

  /// What it stands for.
  final RawGlyph role;

  /// Its size; null takes that of the `IconTheme`.
  final double? size;

  /// Its colour; null takes that of the `IconTheme`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyphs = RetroDesktopTheme.of(context).glyphs;
    // Built below the size and colour, so a role an app draws with a builder reads them too; centred at its own size
    // where a part gives it a fixed cell, as an Icon stands, so a drawn glyph is not stretched to the cell.
    final Widget glyph = Builder(
      builder: (context) => Align(
        widthFactor: 1,
        heightFactor: 1,
        child: glyphs.build(context, role),
      ),
    );
    if (size == null && color == null) return glyph;
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: glyph,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
