import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'weight.dart';

/// An icon of HyperOS: rounded lines or a filled shape, in a box of 24 by 24 unless [box] says otherwise. Make your own
/// from the path of an SVG file.
///
/// ```dart
/// const compass = HyperIconData(
///   'M20.5 12a8.5 8.5 0 1 1-17 0 8.5 8.5 0 1 1 17 0M15 9l-2 4-4 2 2-4z',
/// );
/// ```
///
/// {@category Icons}
@immutable
class HyperIconData {
  /// An icon from the SVG path [path], as lines or, when [filled], as a shape.
  const HyperIconData(
    this.path, {
    this.box = const Size(24, 24),
    this.directional = false,
    this.filled = false,
  });

  /// The path, as in the `d` of an SVG path.
  final String path;

  /// The box that the path is in.
  final Size box;

  /// Whether it is mirrored where the text runs from right to left.
  final bool directional;

  /// Whether it is a filled shape and not lines.
  final bool filled;

  @override
  bool operator ==(Object other) =>
      other is HyperIconData &&
      other.path == path &&
      other.box == box &&
      other.directional == directional &&
      other.filled == filled;

  @override
  int get hashCode => Object.hash(path, box, directional, filled);
}

/// The icons of HyperOS's components, and those for the usual actions of an app.
///
/// {@category Icons}
abstract final class HyperIcons {
  /// A house.
  static const home = HyperIconData(
    'M224,120v96a8,8,0,0,1-8,8H160a8,8,0,0,1-8-8V164a4,4,0,0,0-4-4H108'
    'a4,4,0,0,0-4,4v52a8,8,0,0,1-8,8H40a8,8,0,0,1-8-8V120'
    'a16,16,0,0,1,4.69-11.31l80-80a16,16,0,0,1,22.62,0l80,80'
    'A16,16,0,0,1,224,120Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A house, as an outline.
  static const homeOutline = HyperIconData(
    'M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8M3 10'
    'a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 10v9'
    'a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
  );

  /// A box with a check mark, for tasks.
  static const checklist = HyperIconData(
    'M208,32H48A16,16,0,0,0,32,48V208a16,16,0,0,0,16,16H208'
    'a16,16,0,0,0,16-16V48A16,16,0,0,0,208,32ZM173.66,109.66l-56,56'
    'a8,8,0,0,1-11.32,0l-24-24a8,8,0,0,1,11.32-11.32L112,148.69'
    'l50.34-50.35a8,8,0,0,1,11.32,11.32Z',
    box: Size(256, 256),
    filled: true,
  );

  /// Lines with check marks, as an outline.
  static const checklistOutline = HyperIconData(
    'M13 5h8M13 12h8M13 19h8M3 17l2 2 4-4M3 7l2 2 4-4',
  );

  /// Columns.
  static const chart = HyperIconData(
    'M232,208a8,8,0,0,1-8,8H32a8,8,0,0,1,0-16h8V136a8,8,0,0,1,8-8H72'
    'a8,8,0,0,1,8,8v64H96V88a8,8,0,0,1,8-8h32a8,8,0,0,1,8,8V200h16V40'
    'a8,8,0,0,1,8-8h40a8,8,0,0,1,8,8V200h8A8,8,0,0,1,232,208Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A nut, for settings.
  static const settings = HyperIconData(
    'M223.68,66.15,135.68,18a15.88,15.88,0,0,0-15.36,0l-88,48.17'
    'a16,16,0,0,0-8.32,14v95.64a16,16,0,0,0,8.32,14l88,48.17'
    'a15.88,15.88,0,0,0,15.36,0l88-48.17a16,16,0,0,0,8.32-14V80.18'
    'A16,16,0,0,0,223.68,66.15ZM128,168a40,40,0,1,1,40-40'
    'A40,40,0,0,1,128,168Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A nut, as an outline.
  static const settingsOutline = HyperIconData(
    'M11 3a2 2 0 0 1 2 0l6 3.460a2 2 0 0 1 1 1.730v7.620'
    'a2 2 0 0 1-1 1.730L13 21a2 2 0 0 1-2 0l-6-3.460a2 2 0 0 1-1-1.730'
    'V8.190a2 2 0 0 1 1-1.730zM8.8 12a3.2 3.2 0 1 0 6.4 0'
    'a3.2 3.2 0 1 0 -6.4 0',
  );

  /// A stopwatch, filled.
  static const time = HyperIconData(
    'M128,40a96,96,0,1,0,96,96A96.11,96.11,0,0,0,128,40ZM173.66,101.66'
    'l-40,40a8,8,0,0,1-11.32-11.32l40-40a8,8,0,0,1,11.32,11.32ZM96,16'
    'a8,8,0,0,1,8-8h48a8,8,0,0,1,0,16H104A8,8,0,0,1,96,16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A folder.
  static const folder = HyperIconData(
    'M216,72H131.31L104,44.69A15.88,15.88,0,0,0,92.69,40H40'
    'A16,16,0,0,0,24,56V200.62A15.41,15.41,0,0,0,39.39,216h177.5'
    'A15.13,15.13,0,0,0,232,200.89V88A16,16,0,0,0,216,72ZM40,56H92.69'
    'l16,16H40Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A folder, as an outline.
  static const folderOutline = HyperIconData(
    'M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9'
    'L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z',
  );

  /// A bell.
  static const bell = HyperIconData(
    'M221.8,175.94C216.25,166.38,208,139.33,208,104a80,80,0,1,0-160,0'
    'c0,35.34-8.26,62.38-13.81,71.94A16,16,0,0,0,48,200H88.81'
    'a40,40,0,0,0,78.38,0H208a16,16,0,0,0,13.8-24.06ZM128,216'
    'a24,24,0,0,1-22.62-16h45.24A24,24,0,0,1,128,216Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A person.
  static const user = HyperIconData(
    'M230.93,220a8,8,0,0,1-6.93,4H32a8,8,0,0,1-6.92-12'
    'c15.23-26.33,38.7-45.21,66.09-54.16a72,72,0,1,1,73.66,0'
    'c27.39,8.95,50.86,27.83,66.09,54.16A8,8,0,0,1,230.93,220Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A tag.
  static const tag = HyperIconData(
    'M243.31,136,144,36.69A15.86,15.86,0,0,0,132.69,32H40a8,8,0,0,0-8,8'
    'v92.69A15.86,15.86,0,0,0,36.69,144L136,243.31a16,16,0,0,0,22.63,0'
    'l84.68-84.68a16,16,0,0,0,0-22.63ZM84,96'
    'A12,12,0,1,1,96,84,12,12,0,0,1,84,96Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A flag.
  static const flag = HyperIconData(
    'M232,56V176a8,8,0,0,1-2.76,6'
    'c-15.28,13.23-29.89,18-43.82,18-18.91,0-36.57-8.74-53-16.85'
    'C105.87,170,82.79,158.61,56,179.77V224a8,8,0,0,1-16,0V56'
    'a8,8,0,0,1,2.77-6h0c36-31.18,68.31-15.21,96.79-1.12'
    'C167,62.46,190.79,74.2,218.76,50A8,8,0,0,1,232,56Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A target.
  static const target = HyperIconData(
    'M221.87,83.16A104.1,104.1,0,1,1,195.67,49l22.67-22.68'
    'a8,8,0,0,1,11.32,11.32L167.6,99.71h0l-37.71,37.71-23.95,23.95'
    'a40,40,0,0,0,62-35.67,8,8,0,1,1,16-.9,56,56,0,0,1-95.5,42.79h0'
    'a56,56,0,0,1,73.13-84.43L184.3,60.39'
    'a87.88,87.88,0,1,0,23.13,29.67,8,8,0,0,1,14.44-6.9Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A globe, for the language.
  static const globe = HyperIconData(
    'M128,24h0A104,104,0,1,0,232,128,104.12,104.12,0,0,0,128,24Z'
    'M206.36,88H170.71a135.28,135.28,0,0,0-22.3-45.6'
    'A88.29,88.29,0,0,1,206.37,88ZM216,128a87.61,87.61,0,0,1-3.33,24'
    'H174.16a157.44,157.44,0,0,0,0-48h38.51A87.61,87.61,0,0,1,216,128Z'
    'M128,43a115.27,115.27,0,0,1,26,45H102A115.11,115.11,0,0,1,128,43Z'
    'M102,168H154a115.11,115.11,0,0,1-26,45A115.27,115.27,0,0,1,102,168'
    'ZM98.1,152a140.84,140.84,0,0,1,0-48h59.88a140.84,140.84,0,0,1,0,48'
    'ZM148.45,213.6a135.28,135.28,0,0,0,22.3-45.6h35.66'
    'A88.29,88.29,0,0,1,148.41,213.6Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A palette, for the colours.
  static const palette = HyperIconData(
    'M200.77,53.89A103.27,103.27,0,0,0,128,24h-1.07'
    'A104,104,0,0,0,24,128c0,43,26.58,79.06,69.36,94.17'
    'A32,32,0,0,0,136,192a16,16,0,0,1,16-16h46.21'
    'a31.81,31.81,0,0,0,31.2-24.88,104.43,104.43,0,0,0,2.59-24'
    'A103.28,103.28,0,0,0,200.77,53.89ZM84,168a12,12,0,1,1,12-12'
    'A12,12,0,0,1,84,168ZM84,112a12,12,0,1,1,12-12A12,12,0,0,1,84,112Z'
    'M128,88a12,12,0,1,1,12-12A12,12,0,0,1,128,88ZM172,112'
    'a12,12,0,1,1,12-12A12,12,0,0,1,172,112Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A moon, for dark mode.
  static const moon = HyperIconData(
    'M235.54,150.21a104.84,104.84,0,0,1-37,52.91'
    'A104,104,0,0,1,32,120,103.09,103.09,0,0,1,52.88,57.48'
    'a104.84,104.84,0,0,1,52.91-37,8,8,0,0,1,10,10,88.08,88.08,0,0,0,'
    '109.8,109.8,8,8,0,0,1,10,10Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A sun, for light mode.
  static const sun = HyperIconData(
    'M120,40V16a8,8,0,0,1,16,0V40a8,8,0,0,1-16,0ZM128,64'
    'a64,64,0,1,0,64,64A64.07,64.07,0,0,0,128,64ZM58.34,69.66'
    'A8,8,0,0,0,69.66,58.34l-16-16A8,8,0,0,0,42.34,53.66ZM58.34,186.34'
    'l-16,16a8,8,0,0,0,11.32,11.32l16-16a8,8,0,0,0-11.32-11.32ZM192,72'
    'a8,8,0,0,0,5.66-2.34l16-16a8,8,0,0,0-11.32-11.32l-16,16'
    'A8,8,0,0,0,192,72ZM197.66,186.34a8,8,0,0,0-11.32,11.32l16,16'
    'a8,8,0,0,0,11.32-11.32ZM48,128a8,8,0,0,0-8-8H16a8,8,0,0,0,0,16H40'
    'A8,8,0,0,0,48,128ZM128,208a8,8,0,0,0-8,8v24a8,8,0,0,0,16,0V216'
    'A8,8,0,0,0,128,208ZM240,120H216a8,8,0,0,0,0,16h24a8,8,0,0,0,0-16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// Letters, for the text size.
  static const type = HyperIconData(
    'M200,156c0,6.5-7.33,12-16,12s-16-5.5-16-12,7.33-12,16-12'
    'S200,149.5,200,156ZM232,56V200a16,16,0,0,1-16,16H40'
    'a16,16,0,0,1-16-16V56A16,16,0,0,1,40,40H216A16,16,0,0,1,232,56Z'
    'M143.37,172.88l-44-104a8,8,0,0,0-14.74,0l-44,104'
    'a8,8,0,0,0,14.74,6.24L66.84,152h50.32l11.47,27.12'
    'a8,8,0,0,0,14.74-6.24ZM216,124c0-15.44-14.36-28-32-28'
    'a34.86,34.86,0,0,0-20.78,6.68,8,8,0,0,0,9.56,12.83'
    'A18.84,18.84,0,0,1,184,112c8.56,0,15.8,5.36,16,11.76v8'
    'A35.24,35.24,0,0,0,184,128c-17.64,0-32,12.56-32,28s14.36,28,32,28'
    'a35.13,35.13,0,0,0,16.93-4.26A8,8,0,0,0,216,176ZM73.61,136h36.78'
    'L92,92.53Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A page of a calendar, filled.
  static const calendarFilled = HyperIconData(
    'M208,32H184V24a8,8,0,0,0-16,0v8H88V24a8,8,0,0,0-16,0v8H48'
    'A16,16,0,0,0,32,48V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V48'
    'A16,16,0,0,0,208,32ZM208,80H48V48H72v8a8,8,0,0,0,16,0V48h80v8'
    'a8,8,0,0,0,16,0V48h24Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A clock, filled.
  static const clockFilled = HyperIconData(
    'M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24ZM184,136'
    'H128a8,8,0,0,1-8-8V72a8,8,0,0,1,16,0v48h48a8,8,0,0,1,0,16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// An i in a circle.
  static const infoFilled = HyperIconData(
    'M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24ZM124,72'
    'a12,12,0,1,1-12,12A12,12,0,0,1,124,72ZM136,184a16,16,0,0,1-16-16'
    'V128a8,8,0,0,1,0-16,16,16,0,0,1,16,16v40a8,8,0,0,1,0,16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A picture.
  static const pictureFilled = HyperIconData(
    'M216,40H40A16,16,0,0,0,24,56V200a16,16,0,0,0,16,16H216'
    'a16,16,0,0,0,16-16V56A16,16,0,0,0,216,40ZM156,88a12,12,0,1,1-12,12'
    'A12,12,0,0,1,156,88ZM216,200H40V160.69l46.34-46.35'
    'a8,8,0,0,1,11.32,0h0L165,181.66a8,8,0,0,0,11.32-11.32l-17.66-17.65'
    'L173,138.34a8,8,0,0,1,11.31,0L216,170.07V200Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A page with lines.
  static const documentFilled = HyperIconData(
    'M213.66,82.34l-56-56A8,8,0,0,0,152,24H56A16,16,0,0,0,40,40V216'
    'a16,16,0,0,0,16,16H200a16,16,0,0,0,16-16V88A8,8,0,0,0,213.66,82.34'
    'ZM160,176H96a8,8,0,0,1,0-16h64a8,8,0,0,1,0,16ZM160,144H96'
    'a8,8,0,0,1,0-16h64a8,8,0,0,1,0,16ZM152,88V44l44,44Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A stopwatch.
  static const timerFilled = HyperIconData(
    'M128,40a96,96,0,1,0,96,96A96.11,96.11,0,0,0,128,40ZM173.66,101.66'
    'l-40,40a8,8,0,0,1-11.32-11.32l40-40a8,8,0,0,1,11.32,11.32ZM96,16'
    'a8,8,0,0,1,8-8h48a8,8,0,0,1,0,16H104A8,8,0,0,1,96,16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A microphone.
  static const microphoneFilled = HyperIconData(
    'M80,128V64a48,48,0,0,1,96,0v64a48,48,0,0,1-96,0ZM208,128'
    'a8,8,0,0,0-16,0,64,64,0,0,1-128,0,8,8,0,0,0-16,0,80.11,80.11,0,0,0,'
    '72,79.6V240a8,8,0,0,0,16,0V207.6A80.11,80.11,0,0,0,208,128Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A bin.
  static const trashFilled = HyperIconData(
    'M216,48H176V40a24,24,0,0,0-24-24H104A24,24,0,0,0,80,40v8H40'
    'a8,8,0,0,0,0,16h8V208a16,16,0,0,0,16,16H192a16,16,0,0,0,16-16V64h8'
    'a8,8,0,0,0,0-16ZM112,168a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0Z'
    'M160,168a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0ZM160,48H96V40'
    'a8,8,0,0,1,8-8h48a8,8,0,0,1,8,8Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A shield with a check mark.
  static const shieldFilled = HyperIconData(
    'M208,40H48A16,16,0,0,0,32,56v56'
    'c0,52.72,25.52,84.67,46.93,102.19,23.06,18.86,46,25.26,47,25.53'
    'a8,8,0,0,0,4.2,0c1-.27,23.91-6.67,47-25.53'
    'C198.48,196.67,224,164.72,224,112V56A16,16,0,0,0,208,40Z'
    'M173.68,109.66l-56,56a8,8,0,0,1-11.32,0l-24-24'
    'a8,8,0,0,1,11.32-11.32L112,148.69l50.34-50.35'
    'a8,8,0,0,1,11.32,11.32Z',
    box: Size(256, 256),
    filled: true,
  );

  /// The waves of a wireless network.
  static const wifi = HyperIconData(
    'M144,204a16,16,0,1,1-16-16A16,16,0,0,1,144,204ZM239.61,83.91'
    'a176,176,0,0,0-223.22,0,12,12,0,1,0,15.23,18.55,152,152,0,0,1,'
    '192.76,0,12,12,0,1,0,15.23-18.55ZM207.45,119.64'
    'a128,128,0,0,0-158.9,0,12,12,0,0,0,14.9,18.81,104,104,0,0,1,129.1,'
    '0,12,12,0,0,0,14.9-18.81ZM175.07,155.3'
    'a80.05,80.05,0,0,0-94.14,0,12,12,0,0,0,14.14,19.4,56,56,0,0,1,'
    '65.86,0,12,12,0,1,0,14.14-19.4Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A loudspeaker.
  static const volumeFilled = HyperIconData(
    'M160,32.25V223.69a8.29,8.29,0,0,1-3.91,7.18,8,8,0,0,1-9-.56'
    'l-65.57-51A4,4,0,0,1,80,176.16V79.84a4,4,0,0,1,1.55-3.15l65.57-51'
    'a8,8,0,0,1,10,.16A8.27,8.27,0,0,1,160,32.25ZM60,80H32'
    'A16,16,0,0,0,16,96v64a16,16,0,0,0,16,16H60a4,4,0,0,0,4-4V84'
    'A4,4,0,0,0,60,80ZM186.77,100.84'
    'a8,8,0,0,0-.72,11.3,24,24,0,0,1,0,31.72,8,8,0,1,0,12,10.58,40,40,0,'
    '0,0,0-52.88A8,8,0,0,0,186.74,100.84ZM227.66,74.67'
    'a8,8,0,1,0-11.92,10.66,64,64,0,0,1,0,85.34,8,8,0,1,0,11.92,10.66,'
    '80,80,0,0,0,0-106.66Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A full battery.
  static const batteryFilled = HyperIconData(
    'M88,8a8,8,0,0,1,8-8h64a8,8,0,0,1,0,16H96A8,8,0,0,1,88,8ZM200,56'
    'V224a24,24,0,0,1-24,24H80a24,24,0,0,1-24-24V56A24,24,0,0,1,80,32'
    'h96A24,24,0,0,1,200,56ZM184,56a8,8,0,0,0-8-8H80a8,8,0,0,0-8,8V224'
    'a8,8,0,0,0,8,8h96a8,8,0,0,0,8-8ZM160,64H96a8,8,0,0,0-8,8V208'
    'a8,8,0,0,0,8,8h64a8,8,0,0,0,8-8V72A8,8,0,0,0,160,64Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A lock.
  static const lockFilled = HyperIconData(
    'M208,80H176V56a48,48,0,0,0-96,0V80H48A16,16,0,0,0,32,96V208'
    'a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V96A16,16,0,0,0,208,80Z'
    'M96,56a32,32,0,0,1,64,0V80H96Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A heart.
  static const heart = HyperIconData(
    'M240,102c0,70-103.79,126.66-108.21,129a8,8,0,0,1-7.58,0'
    'C119.79,228.66,16,172,16,102A62.07,62.07,0,0,1,78,40'
    'c20.65,0,38.73,8.88,50,23.89C139.27,48.88,157.35,40,178,40'
    'A62.07,62.07,0,0,1,240,102Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A check mark in a circle.
  static const done = HyperIconData(
    'M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Z'
    'M173.66,109.66l-56,56a8,8,0,0,1-11.32,0l-24-24'
    'a8,8,0,0,1,11.32-11.32L112,148.69l50.34-50.35'
    'a8,8,0,0,1,11.32,11.32Z',
    box: Size(256, 256),
    filled: true,
  );

  /// An open book.
  static const book = HyperIconData(
    'M240,56V200a8,8,0,0,1-8,8H160'
    'a24,24,0,0,0-24,23.94,7.9,7.9,0,0,1-5.12,7.55A8,8,0,0,1,120,232'
    'a24,24,0,0,0-24-24H24a8,8,0,0,1-8-8V56a8,8,0,0,1,8-8H88'
    'a32,32,0,0,1,32,32v87.73'
    'a8.17,8.17,0,0,0,7.47,8.25,8,8,0,0,0,8.53-8V80a32,32,0,0,1,32-32'
    'h64A8,8,0,0,1,240,56Z',
    box: Size(256, 256),
    filled: true,
  );

  /// Four squares.
  static const grid = HyperIconData(
    'M120,56v48a16,16,0,0,1-16,16H56a16,16,0,0,1-16-16V56'
    'A16,16,0,0,1,56,40h48A16,16,0,0,1,120,56ZM200,40H152'
    'a16,16,0,0,0-16,16v48a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V56'
    'A16,16,0,0,0,200,40ZM104,136H56a16,16,0,0,0-16,16v48'
    'a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V152A16,16,0,0,0,104,136Z'
    'M200,136H152a16,16,0,0,0-16,16v48a16,16,0,0,0,16,16h48'
    'a16,16,0,0,0,16-16V152A16,16,0,0,0,200,136Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A shop.
  static const shop = HyperIconData(
    'M231.69,93.81,217.35,43.6A16.07,16.07,0,0,0,202,32H54'
    'A16.07,16.07,0,0,0,38.65,43.6L24.31,93.81A7.94,7.94,0,0,0,24,96v16'
    'a40,40,0,0,0,16,32v72a8,8,0,0,0,8,8H208a8,8,0,0,0,8-8V144'
    'a40,40,0,0,0,16-32V96A7.94,7.94,0,0,0,231.69,93.81ZM88,112'
    'a24,24,0,0,1-35.12,21.26,7.88,7.88,0,0,0-1.82-1.06'
    'A24,24,0,0,1,40,112v-8H88ZM152,112a24,24,0,0,1-48,0v-8h48ZM216,112'
    'a24,24,0,0,1-11.07,20.2,8.08,8.08,0,0,0-1.8,1.05'
    'A24,24,0,0,1,168,112v-8h48Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A compass.
  static const compass = HyperIconData(
    'M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Z'
    'M179.58,81.79l-32,64a4.08,4.08,0,0,1-1.79,1.79l-64,32'
    'a4,4,0,0,1-5.37-5.37l32-64a4.08,4.08,0,0,1,1.79-1.79l64-32'
    'A4,4,0,0,1,179.58,81.79Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A piece of a puzzle.
  static const puzzle = HyperIconData(
    'M165.78,224H208a16,16,0,0,0,16-16V170.35A8,8,0,0,0,212.94,163'
    'a23.37,23.37,0,0,1-8.94,1.77c-13.23,0-24-11.1-24-24.73'
    's10.77-24.73,24-24.73a23.37,23.37,0,0,1,8.94,1.77'
    'A8,8,0,0,0,224,109.65V72a16,16,0,0,0-16-16H171.78'
    'a35.36,35.36,0,0,0,.22-4,36,36,0,0,0-72,0,35.36,35.36,0,0,0,.22,4'
    'H64A16,16,0,0,0,48,72v32.22'
    'a35.36,35.36,0,0,0-4-.22,36,36,0,0,0,0,72,35.36,35.36,0,0,0,4-.22'
    'V208a16,16,0,0,0,16,16h42.22',
    box: Size(256, 256),
    filled: true,
  );

  /// A brush.
  static const brush = HyperIconData(
    'M232,32a8,8,0,0,0-8-8c-44.08,0-89.31,49.71-114.43,82.63'
    'A60,60,0,0,0,32,164c0,30.88-19.54,44.73-20.47,45.37'
    'A8,8,0,0,0,16,224H92a60,60,0,0,0,57.37-77.57'
    'C182.3,121.31,232,76.08,232,32ZM124.42,113.55'
    'q5.14-6.66,10.09-12.55A76.23,76.23,0,0,1,155,121.49'
    'q-5.9,4.94-12.55,10.09A60.54,60.54,0,0,0,124.42,113.55Z'
    'M167.12,110.87a92.57,92.57,0,0,0-22-22'
    'c31.78-34.53,55.75-45,69.9-47.91'
    'C212.17,55.12,201.65,79.09,167.12,110.87Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A triangle that points to the end.
  static const play = HyperIconData(
    'M240,128a15.74,15.74,0,0,1-7.6,13.51L88.32,229.65'
    'a16,16,0,0,1-16.2.3A15.86,15.86,0,0,1,64,216.13V39.87'
    'a15.86,15.86,0,0,1,8.12-13.82,16,16,0,0,1,16.2.3L232.4,114.49'
    'A15.74,15.74,0,0,1,240,128Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A filled square.
  static const stop = HyperIconData(
    'M216,56V200a16,16,0,0,1-16,16H56a16,16,0,0,1-16-16V56'
    'A16,16,0,0,1,56,40H200A16,16,0,0,1,216,56Z',
    box: Size(256, 256),
    filled: true,
  );

  /// Two bars beside each other.
  static const pause = HyperIconData(
    'M216,48V208a16,16,0,0,1-16,16H160a16,16,0,0,1-16-16V48'
    'a16,16,0,0,1,16-16h40A16,16,0,0,1,216,48ZM96,32H56'
    'A16,16,0,0,0,40,48V208a16,16,0,0,0,16,16H96a16,16,0,0,0,16-16V48'
    'A16,16,0,0,0,96,32Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A star, for a rating.
  static const star = HyperIconData(
    'M234.29,114.85l-45,38.83L203,211.75a16.4,16.4,0,0,1-24.5,17.82'
    'L128,198.49,77.47,229.57A16.4,16.4,0,0,1,53,211.75'
    'l13.76-58.07-45-38.83A16.46,16.46,0,0,1,31.08,86'
    'l59-4.76,22.76-55.08a16.36,16.36,0,0,1,30.27,0l22.75,55.08,59,4.76'
    'a16.46,16.46,0,0,1,9.37,28.86Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A speech bubble.
  static const chat = HyperIconData(
    'M232,128A104,104,0,0,1,79.12,219.82L45.07,231.17'
    'a16,16,0,0,1-20.24-20.24l11.35-34.05A104,104,0,1,1,232,128Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A speech bubble, as an outline.
  static const chatOutline = HyperIconData(
    'M2.992 16.342a2 2 0 0 1 .094 1.167l-1.065 3.29'
    'a1 1 0 0 0 1.236 1.168l3.413-.998'
    'a2 2 0 0 1 1.099.092 10 10 0 1 0-4.777-4.719',
  );

  /// Small stars, for an assistant.
  static const sparkle = HyperIconData(
    'M208,144a15.78,15.78,0,0,1-10.42,14.94L146,178l-19,51.62'
    'a15.92,15.92,0,0,1-29.88,0L78,178l-51.62-19'
    'a15.92,15.92,0,0,1,0-29.88L78,110l19-51.62'
    'a15.92,15.92,0,0,1,29.88,0L146,110l51.62,19'
    'A15.78,15.78,0,0,1,208,144ZM152,48h16V64a8,8,0,0,0,16,0V48h16'
    'a8,8,0,0,0,0-16H184V16a8,8,0,0,0-16,0V32H152a8,8,0,0,0,0,16Z'
    'M240,80h-8V72a8,8,0,0,0-16,0v8h-8a8,8,0,0,0,0,16h8v8'
    'a8,8,0,0,0,16,0V96h8a8,8,0,0,0,0-16Z',
    box: Size(256, 256),
    filled: true,
  );

  /// A written page.
  static const sheet = HyperIconData(
    'M6.400 1.800h11.200A3 3 0 0 1 20.600 4.800v14.400a3 3 0 0 1-3 3'
    'H6.400a3 3 0 0 1-3-3V4.800a3 3 0 0 1 3-3zM7.800 7'
    'a.65.65 0 0 0 0 1.300h8.400a.65.65 0 0 0 0-1.300zM7.800 11.350'
    'a.65.65 0 0 0 0 1.300h8.400a.65.65 0 0 0 0-1.300zM7.800 15.700'
    'a.65.65 0 0 0 0 1.300h4.600a.65.65 0 0 0 0-1.300z',
    filled: true,
  );

  /// A plus.
  static const add = HyperIconData('M5 12h14M12 5v14');

  /// A minus.
  static const remove = HyperIconData('M5 12h14');

  /// A cross.
  static const close = HyperIconData('M4 4 20 20M20 4 4 20');

  /// A check mark.
  static const check = HyperIconData('M3.500 12.800 9.600 19 20.500 5.500');

  /// A magnifying glass.
  static const search = HyperIconData(
    'M21 21l-4.34-4.34M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0',
  );

  /// Two sliders.
  static const filter = HyperIconData(
    'M2.500 7.500h10.200M19.300 7.500h2.200M2.500 16.500h2.200'
    'M11.300 16.500h10.200M12.9 7.5a3.1 3.1 0 1 0 6.2 0'
    'a3.1 3.1 0 1 0 -6.2 0M4.9 16.5a3.1 3.1 0 1 0 6.2 0'
    'a3.1 3.1 0 1 0 -6.2 0',
  );

  /// Three dots above each other.
  static const more = HyperIconData(
    'M10.45 4.2a1.55 1.55 0 1 0 3.1 0a1.55 1.55 0 1 0 -3.1 0M10.45 12'
    'a1.55 1.55 0 1 0 3.1 0a1.55 1.55 0 1 0 -3.1 0M10.45 19.8'
    'a1.55 1.55 0 1 0 3.1 0a1.55 1.55 0 1 0 -3.1 0',
    filled: true,
  );

  /// Three lines.
  static const menu = HyperIconData('M4 5h16M4 12h16M4 19h16');

  /// A window with a sidebar.
  static const sidebar = HyperIconData(
    'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14'
    'a2 2 0 0 1 2 -2zM9 3v18',
  );

  /// Back, toward the start of a line.
  static const back = HyperIconData(
    'M16.200 3.200 7.400 12l8.800 8.800',
    directional: true,
  );

  /// Forward, toward the end of a line.
  static const forward = HyperIconData(
    'M7.800 3.200 16.600 12l-8.800 8.800',
    directional: true,
  );

  /// The arrow at the end of a row, narrower than the others.
  static const go = HyperIconData(
    'M1.200 1.200 7.700 7.500 1.200 13.800',
    box: Size(9, 15),
    directional: true,
  );

  /// Two arrows, for a field that opens a menu.
  static const updown = HyperIconData(
    'M1.800 6 5.500 2.200 9.200 6M1.800 11l3.700 3.800L9.200 11',
    box: Size(11, 17),
  );

  /// A chevron down.
  static const chevronDown = HyperIconData('M6 9l6 6 6-6');

  /// A chevron up.
  static const chevronUp = HyperIconData('M18 15l-6-6-6 6');

  /// A chevron toward the end of a line.
  static const chevronEnd = HyperIconData('M9 18l6-6-6-6', directional: true);

  /// A chevron toward the start of a line.
  static const chevronStart = HyperIconData(
    'M15 18l-6-6 6-6',
    directional: true,
  );

  /// Two chevrons apart: a column that can be sorted.
  static const sortable = HyperIconData('M7 15l5 5 5-5M7 9l5-5 5 5');

  /// An arrow beside lines that get shorter.
  static const sort = HyperIconData(
    'M3 16l4 4 4-4M7 20V4M11 4h10M11 8h7M11 12h4',
  );

  /// Two arrows that pass each other.
  static const swap = HyperIconData(
    'M8 3 4 7l4 4M4 7h16M16 21l4-4-4-4M20 17H4',
  );

  /// An arrow back.
  static const arrowBack = HyperIconData(
    'M12 19l-7-7 7-7M19 12H5',
    directional: true,
  );

  /// An arrow forward.
  static const arrowForward = HyperIconData(
    'M5 12h14M12 5l7 7-7 7',
    directional: true,
  );

  /// An arrow up.
  static const arrowUp = HyperIconData('M5 12l7-7 7 7M12 19V5');

  /// An arrow down.
  static const arrowDown = HyperIconData('M12 5v14M19 12l-7 7-7-7');

  /// A pencil.
  static const edit = HyperIconData(
    'M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83'
    'l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z'
    'M15 5l4 4',
  );

  /// A waste bin.
  static const trash = HyperIconData(
    'M10 11v6M14 11v6M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6M3 6h18'
    'M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2',
  );

  /// Two sheets.
  static const copy = HyperIconData(
    'M10 8h10a2 2 0 0 1 2 2v10a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-10'
    'a2 2 0 0 1 2 -2zM4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10'
    'c1.1 0 2 .9 2 2',
  );

  /// Three points that are joined.
  static const share = HyperIconData(
    'M15 5a3 3 0 1 0 6 0a3 3 0 1 0 -6 0M3 12a3 3 0 1 0 6 0'
    'a3 3 0 1 0 -6 0M15 19a3 3 0 1 0 6 0a3 3 0 1 0 -6 0M8.59 13.51'
    'L15.42 17.49M15.41 6.51L8.59 10.49',
  );

  /// An arrow up out of a tray.
  static const upload = HyperIconData(
    'M12 3v12M17 8l-5-5-5 5M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4',
  );

  /// Two arrows in a circle, for repeating.
  static const repeat = HyperIconData(
    'M17 2l4 4-4 4M3 11v-1a4 4 0 0 1 4-4h14M7 22l-4-4 4-4M21 13v1'
    'a4 4 0 0 1-4 4H3',
  );

  /// An arrow that turns back.
  static const undo = HyperIconData(
    'M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8M3 3v5h5',
  );

  /// A paper clip, for a file with a message.
  static const attach = HyperIconData(
    'M16 6l-8.414 8.586a2 2 0 0 0 2.829 2.829l8.414-8.586'
    'a4 4 0 1 0-5.657-5.657l-8.379 8.551a6 6 0 1 0 8.485 8.485'
    'l8.379-8.551',
  );

  /// A microphone.
  static const microphone = HyperIconData(
    'M12 19v3M19 10v2a7 7 0 0 1-14 0v-2M12 2h0a3 3 0 0 1 3 3v7'
    'a3 3 0 0 1 -3 3h0a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3z',
  );

  /// A picture.
  static const picture = HyperIconData(
    'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14'
    'a2 2 0 0 1 2 -2zM7 9a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M21 15'
    'l-3.086-3.086a2 2 0 0 0-2.828 0L6 21',
  );

  /// A pipette, for taking a colour from the screen.
  static const pipette = HyperIconData(
    'M12 9l-8.414 8.414A2 2 0 0 0 3 18.828v1.344a2 2 0 0 1-.586 1.414'
    'A2 2 0 0 1 3.828 21h1.344a2 2 0 0 0 1.414-.586L15 12M18 9l.4.4'
    'a1 1 0 1 1-3 3l-3.8-3.8a1 1 0 1 1 3-3l.4.4 3.4-3.4a1 1 0 1 1 3 3z'
    'M2 22l.414-.414',
  );

  /// A written page, as an outline.
  static const document = HyperIconData(
    'M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7ZM14 2v4'
    'a2 2 0 0 0 2 2h4M10 9H8M16 13H8M16 17H8',
  );

  /// Sheets on top of each other.
  static const layers = HyperIconData(
    'M12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91'
    'a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83zM2 12a1 1 0 0 0 .58.91'
    'l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9A1 1 0 0 0 22 12M2 17'
    'a1 1 0 0 0 .58.91l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9'
    'A1 1 0 0 0 22 17',
  );

  /// An arrow out of a door.
  static const logOut = HyperIconData(
    'M16 17l5-5-5-5M21 12H9M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4',
  );

  /// A calendar page.
  static const calendar = HyperIconData(
    'M8 2v4M16 2v4M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14'
    'a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2zM3 10h18',
  );

  /// A clock.
  static const clock = HyperIconData(
    'M12 6v6l4 2M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0',
  );

  /// A stopwatch.
  static const timer = HyperIconData(
    'M10 2L14 2M12 14L15 11M4 14a8 8 0 1 0 16 0a8 8 0 1 0 -16 0',
  );

  /// An open eye.
  static const reveal = HyperIconData(
    'M2.062 12.348'
    'a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 '
    '10.75 10.75 0 0 1-19.876 0M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0',
  );

  /// An eye with a line through it.
  static const conceal = HyperIconData(
    'M10.733 5.076'
    'a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.747 10.747 '
    '0 0 1-1.444 2.49M14.084 14.158a3 3 0 0 1-4.242-4.242M17.479 17.499'
    'a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 '
    '1 4.446-5.143M2 2l20 20',
  );

  /// An i in a circle.
  static const info = HyperIconData(
    'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0M12 16v-4M12 8h.01',
  );

  /// A check mark in a circle.
  static const success = HyperIconData(
    'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0M9 12l2 2 4-4',
  );

  /// An exclamation mark in a triangle.
  static const warning = HyperIconData(
    'M21.73 18l-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16'
    'a2 2 0 0 0 1.73-3M12 9v4M12 17h.01',
  );

  /// An exclamation mark in a circle.
  static const error = HyperIconData(
    'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0M12 8L12 12M12 16L12.01 16',
  );

  /// A cross in a circle.
  static const clear = HyperIconData(
    'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0M15 9l-6 6M9 9l6 6',
  );

  /// Six dots, for a row that can be moved.
  static const dragHandle = HyperIconData(
    'M8 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0M8 5a1 1 0 1 0 2 0'
    'a1 1 0 1 0 -2 0M8 19a1 1 0 1 0 2 0a1 1 0 1 0 -2 0M14 12'
    'a1 1 0 1 0 2 0a1 1 0 1 0 -2 0M14 5a1 1 0 1 0 2 0a1 1 0 1 0 -2 0'
    'M14 19a1 1 0 1 0 2 0a1 1 0 1 0 -2 0',
  );

  /// Three quarters of a ring.
  static const busy = HyperIconData('M21 12a9 9 0 1 1-6.219-8.56');
}

/// The icons that ui_core's widgets show in HyperOS.
final RawGlyphs hyperGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: HyperIcons.back,
    RawGlyph.forward: HyperIcons.forward,
    RawGlyph.close: HyperIcons.close,
    RawGlyph.menu: HyperIcons.menu,
    RawGlyph.more: HyperIcons.more,
    RawGlyph.expand: HyperIcons.chevronDown,
    RawGlyph.collapse: HyperIcons.chevronUp,
    RawGlyph.dropdown: HyperIcons.chevronDown,
    RawGlyph.chevronStart: HyperIcons.chevronStart,
    RawGlyph.chevronEnd: HyperIcons.chevronEnd,
    RawGlyph.check: HyperIcons.check,
    RawGlyph.indeterminate: HyperIcons.remove,
    RawGlyph.search: HyperIcons.search,
    RawGlyph.clear: HyperIcons.clear,
    RawGlyph.calendar: HyperIcons.calendar,
    RawGlyph.clock: HyperIcons.clock,
    RawGlyph.reveal: HyperIcons.reveal,
    RawGlyph.conceal: HyperIcons.conceal,
    RawGlyph.sortAscending: HyperIcons.arrowUp,
    RawGlyph.sortDescending: HyperIcons.arrowDown,
    RawGlyph.sortable: HyperIcons.sortable,
    RawGlyph.dragHandle: HyperIcons.dragHandle,
    RawGlyph.add: HyperIcons.add,
    RawGlyph.remove: HyperIcons.remove,
    RawGlyph.upload: HyperIcons.upload,
    RawGlyph.busy: HyperIcons.busy,
    RawGlyph.info: HyperIcons.info,
    RawGlyph.success: HyperIcons.success,
    RawGlyph.warning: HyperIcons.warning,
    RawGlyph.error: HyperIcons.error,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) => HyperIcon(
      HyperIconData(value.path, box: value.box, filled: value.filled),
    ),
});

/// Shows a [HyperIconData] in the size and colour of the [IconTheme].
///
/// {@category Icons}
class HyperIcon extends StatelessWidget {
  /// Shows [icon]. Without a [semanticLabel] a screen reader leaves it out.
  const HyperIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.weight,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final HyperIconData icon;

  /// Its size; null takes that of the [IconTheme].
  final double? size;

  /// Its colour; null takes that of the [IconTheme].
  final Color? color;

  /// The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
  final double? weight;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it grows with the text size; null takes the setting of the [IconTheme], which is yes in HyperOS.
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 22;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    final own = Size(s * icon.box.width / icon.box.height, s);
    Widget glyph = CustomPaint(
      size: own,
      painter: _IconPainter(
        hyperIconPath(icon),
        color ?? theme.color ?? const Color(0xFF888888),
        weight ?? HyperIconWeight.of(context),
        box: icon.box,
        filled: icon.filled,
      ),
    );
    if (icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: SizedBox.fromSize(size: own, child: glyph),
    );
  }
}

final Map<String, Path> _paths = <String, Path>{};

/// The path of [icon].
Path hyperIconPath(HyperIconData icon) =>
    _paths[icon.path] ??= hyperSvgPath(icon.path)
      ..fillType = icon.filled ? PathFillType.evenOdd : PathFillType.nonZero;

class _IconPainter extends CustomPainter {
  const _IconPainter(
    this.path,
    this.color,
    this.weight, {
    required this.box,
    required this.filled,
  });

  final Path path;
  final Color color;
  final double weight;
  final Size box;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (!filled) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas
      ..save()
      ..scale(size.height / box.height)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path ||
      old.color != color ||
      old.weight != weight ||
      old.box != box ||
      old.filled != filled;
}

/// Reads an SVG path.
@visibleForTesting
Path hyperSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var cx = 0.0, cy = 0.0; // the last control point
  var last = '';
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);
  // Arc flags may be written together ("a1 1 0 1 0 .001 0").
  double flag() {
    final t = tokens[i];
    if (t.length > 1 &&
        (t.startsWith('0') || t.startsWith('1')) &&
        !t.contains('.')) {
      tokens[i] = t.substring(1);
      return double.parse(t[0]);
    }
    i++;
    return double.parse(t);
  }

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0;
    final oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
        last = 'M';
        continue;
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'S':
        final x1 = last == 'C' || last == 'S' ? 2 * x - cx : x;
        final y1 = last == 'C' || last == 'S' ? 2 * y - cy : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'T':
        final x1 = last == 'Q' || last == 'T' ? 2 * x - cx : x;
        final y1 = last == 'Q' || last == 'T' ? 2 * y - cy : y;
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag() != 0, sweep = flag() != 0;
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        // A close takes no numbers: one after it would never be consumed.
        if (i < tokens.length && !isCmd(tokens[i])) {
          throw FormatException('A number after a close', d);
        }
      default:
        throw FormatException('Not a path command: $cmd', d);
    }
    last = cmd.toUpperCase();
  }
  return path;
}
