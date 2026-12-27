import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The eight colours that live in every edge.
///
/// They stand along an edge as separate patches with dark between them, never
/// as one smooth rainbow, and a part that is on is lit by them from below.
/// Give an app's own eight in the order of the names, warm to cool; two or
/// three that repeat make a quieter light.
///
/// ```dart
/// AuroraApp(theme: AuroraThemeData.light(lights: AuroraLights.dusk), home: const Today())
/// ```
///
/// {@category Theme}
@immutable
class AuroraLights with Diagnosticable {
  /// The eight colours.
  const AuroraLights({
    required this.amber,
    required this.rose,
    required this.magenta,
    required this.violet,
    required this.blue,
    required this.sky,
    required this.teal,
    required this.green,
  });

  /// Eight colours from [colors], taken round again when there are fewer.
  factory AuroraLights.from(List<Color> colors) {
    assert(colors.isNotEmpty, 'an edge holds at least one colour');
    Color at(int i) => colors[i % colors.length];
    return AuroraLights(
      amber: at(0),
      rose: at(1),
      magenta: at(2),
      violet: at(3),
      blue: at(4),
      sky: at(5),
      teal: at(6),
      green: at(7),
    );
  }

  /// All the colours of the sky: the package's own.
  static const AuroraLights boreal = AuroraLights(
    amber: Color(0xFFFFAE3B),
    rose: Color(0xFFFF4674),
    magenta: Color(0xFFDF48E8),
    violet: Color(0xFF8657FF),
    blue: Color(0xFF3A78FF),
    sky: Color(0xFF27B3F7),
    teal: Color(0xFF17CDB6),
    green: Color(0xFF3DDB70),
  );

  /// Reds and ambers with a little violet, as in a strong solar storm.
  static const AuroraLights storm = AuroraLights(
    amber: Color(0xFFFFBF47),
    rose: Color(0xFFFF4356),
    magenta: Color(0xFFFF52A8),
    violet: Color(0xFFA052FF),
    blue: Color(0xFFFF6433),
    sky: Color(0xFFFF8A55),
    teal: Color(0xFFFF9B2B),
    green: Color(0xFFFFCA63),
  );

  /// Blues and violets, the hour after sunset.
  static const AuroraLights dusk = AuroraLights(
    amber: Color(0xFF9CE2FF),
    rose: Color(0xFF9D66FF),
    magenta: Color(0xFFBD76FF),
    violet: Color(0xFF665DFF),
    blue: Color(0xFF3A78FF),
    sky: Color(0xFF33B2FF),
    teal: Color(0xFF34CDE4),
    green: Color(0xFF5796FF),
  );

  /// Greens and teals over cold water, the commonest northern lights.
  static const AuroraLights fjord = AuroraLights(
    amber: Color(0xFFB9EC5A),
    rose: Color(0xFF33D49A),
    magenta: Color(0xFF1FA9C9),
    violet: Color(0xFF2E86E8),
    blue: Color(0xFF0FA58C),
    sky: Color(0xFF22B8E0),
    teal: Color(0xFF14C9A8),
    green: Color(0xFF4BE06A),
  );

  /// Pinks and violets, as the lower edge of a strong display.
  static const AuroraLights heather = AuroraLights(
    amber: Color(0xFFFF9E7A),
    rose: Color(0xFFFF4E8E),
    magenta: Color(0xFFE24BE0),
    violet: Color(0xFF9A5BFF),
    blue: Color(0xFF7F5BFF),
    sky: Color(0xFFC77BFF),
    teal: Color(0xFFF56FB0),
    green: Color(0xFFF7A1C4),
  );

  /// White light, without a hue.
  static const AuroraLights moon = AuroraLights(
    amber: Color(0xFFFFFFFF),
    rose: Color(0xFFD8DBE1),
    magenta: Color(0xFFB4B8C0),
    violet: Color(0xFF8B9099),
    blue: Color(0xFFA4A9B2),
    sky: Color(0xFFE4E6EA),
    teal: Color(0xFFC2C6CD),
    green: Color(0xFFF1F2F4),
  );

  /// Reds: what is wrong, and an action that destroys something.
  static const AuroraLights danger = AuroraLights(
    amber: Color(0xFFFF7A6A),
    rose: Color(0xFFFF4242),
    magenta: Color(0xFFFF5470),
    violet: Color(0xFFDB3452),
    blue: Color(0xFFFF344B),
    sky: Color(0xFFFF6A5E),
    teal: Color(0xFFFF5A4C),
    green: Color(0xFFFF4F4A),
  );

  /// One of the eight.
  final Color amber, rose, magenta, violet, blue, sky, teal, green;

  /// The eight in order.
  List<Color> get colors => [
    amber,
    rose,
    magenta,
    violet,
    blue,
    sky,
    teal,
    green,
  ];

  /// Between [a] and [b].
  static AuroraLights lerp(AuroraLights a, AuroraLights b, double t) {
    if (identical(a, b) || a == b) return a;
    final x = a.colors;
    final y = b.colors;
    return AuroraLights.from([
      for (var i = 0; i < 8; i++) Color.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is AuroraLights && listEquals(other.colors, colors);

  @override
  int get hashCode => Object.hashAll(colors);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Color>('colors', colors));
  }
}

final Expando<Float64List> _linear = Expando<Float64List>();

/// [lights] as the program adds them: near linear light, three numbers a
/// colour. Not exported.
Float64List auroraLinear(AuroraLights lights) {
  final kept = _linear[lights];
  if (kept != null) return kept;
  final out = Float64List(24);
  final colors = lights.colors;
  for (var i = 0; i < 8; i++) {
    final c = colors[i];
    out[i * 3] = c.r * c.r;
    out[i * 3 + 1] = c.g * c.g;
    out[i * 3 + 2] = c.b * c.b;
  }
  return _linear[lights] = out;
}
