/// Comic's icons, from Lucide.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The icons that Comic uses, from Lucide.
abstract final class ComicGlyphs {
  /// An icon for every role.
  ///
  /// ```dart
  /// final theme = ComicThemeData(glyphs: RawGlyphs({RawGlyph.close: (context) => const Text('×')}));
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons({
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
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.chevronUp,
    RawGlyph.sortDescending: LucideIcons.chevronDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.octagonAlert,
  });

  /// A plus.
  static const IconData add = LucideIcons.plus;

  /// An arrow to the left.
  static const IconData arrowLeft = LucideIcons.arrowLeft;

  /// An arrow to the right.
  static const IconData arrowRight = LucideIcons.arrowRight;

  /// An arrow back. In a language that is read from right to left it points to
  /// the right.
  static const IconData back = LucideIcons.arrowLeftDir;

  /// A bell.
  static const IconData bell = LucideIcons.bell;

  /// An open book, such as for a library.
  static const IconData book = LucideIcons.bookOpen;

  /// A bookmark, for something that is saved.
  static const IconData bookmark = LucideIcons.bookmark;

  /// A calendar.
  static const IconData calendar = LucideIcons.calendar;

  /// A camera.
  static const IconData camera = LucideIcons.camera;

  /// A check mark.
  static const IconData check = LucideIcons.check;

  /// An arrowhead down.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// An arrowhead to the left.
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// An arrowhead to the right.
  static const IconData chevronRight = LucideIcons.chevronRight;

  /// An arrowhead up.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// A check mark in a circle.
  static const IconData circleCheck = LucideIcons.circleCheck;

  /// A cross, to clear a field.
  static const IconData clear = LucideIcons.x;

  /// A cross, to close something.
  static const IconData close = LucideIcons.x;

  /// A contact card.
  static const IconData contacts = LucideIcons.contact;

  /// An exclamation mark in an octagon, for an error.
  static const IconData danger = LucideIcons.octagonAlert;

  /// A trash can, to delete something.
  static const IconData delete = LucideIcons.trash2;

  /// A computer and a phone.
  static const IconData devices = LucideIcons.monitorSmartphone;

  /// A pencil, to edit something.
  static const IconData edit = LucideIcons.pencil;

  /// An envelope.
  static const IconData email = LucideIcons.mail;

  /// An arrow out of a box, for a link to another site.
  static const IconData external = LucideIcons.externalLink;

  /// An arrowhead forward. In a language that is read from right to left it
  /// points to the left.
  static const IconData forward = LucideIcons.chevronRightDir;

  /// A heart, such as for a favourite.
  static const IconData heart = LucideIcons.heart;

  /// A crossed-out eye, to hide something.
  static const IconData hide = LucideIcons.eyeOff;

  /// A house.
  static const IconData house = LucideIcons.house;

  /// An "i" in a circle, for information.
  static const IconData info = LucideIcons.info;

  /// A key.
  static const IconData key = LucideIcons.keyRound;

  /// A pin on a map.
  static const IconData location = LucideIcons.mapPin;

  /// A lock.
  static const IconData lock = LucideIcons.lock;

  /// A pin on a map.
  static const IconData mapPin = LucideIcons.mapPin;

  /// A microphone.
  static const IconData microphone = LucideIcons.mic;

  /// A minus.
  static const IconData minus = LucideIcons.minus;

  /// Three dots, for a menu.
  static const IconData more = LucideIcons.ellipsis;

  /// A bell, for notifications.
  static const IconData notifications = LucideIcons.bell;

  /// An exclamation mark in an octagon.
  static const IconData octagonAlert = LucideIcons.octagonAlert;

  /// An arrowhead forward. In a language that is read from right to left it
  /// points to the left.
  static const IconData open = LucideIcons.chevronRightDir;

  /// An hourglass, for something that isn't ready.
  static const IconData pending = LucideIcons.hourglass;

  /// A person.
  static const IconData person = LucideIcons.userRound;

  /// A phone.
  static const IconData phone = LucideIcons.phone;

  /// A picture.
  static const IconData photos = LucideIcons.image;

  /// A plus.
  static const IconData plus = LucideIcons.plus;

  /// Two round arrows, to load something again.
  static const IconData refresh = LucideIcons.refreshCw;

  /// A minus.
  static const IconData remove = LucideIcons.minus;

  /// A magnifying glass.
  static const IconData search = LucideIcons.search;

  /// A paper plane, to send something. It is mirrored in a language that is
  /// read from right to left.
  static const IconData send = LucideIcons.sendDir;

  /// A paper plane that flies sideways. It is mirrored in a language that is
  /// read from right to left.
  static const IconData sendHorizontal = LucideIcons.sendHorizontalDir;

  /// A gear.
  static const IconData settings = LucideIcons.settings;

  /// Three connected dots, to share something.
  static const IconData share = LucideIcons.share2;

  /// Three connected dots, to share something.
  static const IconData share2 = LucideIcons.share2;

  /// An eye, to show something.
  static const IconData show = LucideIcons.eye;

  /// An arrow out of a door, to sign out. It is mirrored in a language that is
  /// read from right to left.
  static const IconData signOut = LucideIcons.logOutDir;

  /// A star.
  static const IconData star = LucideIcons.star;

  /// A check mark in a circle, for success.
  static const IconData success = LucideIcons.circleCheck;

  /// A clock.
  static const IconData time = LucideIcons.clock;

  /// A trash can.
  static const IconData trash2 = LucideIcons.trash2;

  /// An exclamation mark in a triangle.
  static const IconData triangleAlert = LucideIcons.triangleAlert;

  /// An arrow up, to upload something.
  static const IconData upload = LucideIcons.upload;

  /// A check mark in a badge, for something verified.
  static const IconData verified = LucideIcons.badgeCheck;

  /// An exclamation mark in a triangle, for a warning.
  static const IconData warning = LucideIcons.triangleAlert;

  /// A cross.
  static const IconData x = LucideIcons.x;
}
