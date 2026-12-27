part of 'pixel_loader.dart';

// The pictures are those of React Spectrum's pixel loader.
// Copyright Adobe, Apache License 2.0; changed into Dart.
// See THIRD_PARTY_NOTICES.

/// A small picture of squares, up to seven by seven, for a
/// [SpectrumPixelLoader].
///
/// {@category Icons}
enum SpectrumPixelPicture {
  /// A brush.
  brush(2, '0616261535243433434252516160'),

  /// An eye.
  eye(2, '253545143454032333436312223252213141'),

  /// A hourglass.
  hourglass(
    1,
    '061626364656661525354555142444542333431222324252115100102030405060',
  ),

  /// A magnifier.
  magnifier(2, '6655142434034302420141102030'),

  /// A crop.
  crop(2, '561525354555651413531252011131415110'),

  /// A flower.
  flower(2, '36352444235312426201215110'),

  /// An image.
  image(
    1,
    '061626364656660515253545556504142434546403236302426201610010203040'
    '5060',
  ),

  /// A lasso.
  lasso(2, '16251424033343530262116120304050'),

  /// A page.
  page(1, '061626364656660565046403334353630232620131510010203040'),

  /// A wand.
  wand(2, '66550444231232210040'),

  /// A bar chart.
  barChart(2, '06264666254565042444641363224262315160'),

  /// A dial.
  dial(2, '056504346403436312522131'),

  /// A folder.
  folder(1, '0616263646566605650464036302324252621121'),

  /// An arrow.
  arrow(2, '0615352444645363425262'),

  /// A cloud.
  cloud(1, '05152535455565046413531222523141'),

  /// A comment.
  comment(1, '161525143444540363026201611020304050'),

  /// A filter.
  filter(1, '26362545244423431252016100102030405060'),

  /// A microphone.
  microphone(1, '162636462535144403134353124211412030'),

  /// A pencil.
  pencil(2, '0616260515350444135322426231614050'),

  /// A potion.
  potion(1, '16263646560565042464133353224221411020304050'),

  /// A slider.
  slider(1, '46051525355565442302123242526221'),

  /// A timeline.
  timeline(1, '3605153545556504143444546433224211511020304050'),

  /// An eyedropper.
  eyedropper(1, '061605251434234363324252415161305060'),

  /// A document.
  document(1, '06162636465666056504640363024252620141510010203040'),

  /// A line chart.
  lineChart(2, '062646660525456524446423630242621131512060'),

  /// A cart.
  cart(1, '16461424344454135312621121314151610010'),

  /// A shop.
  shop(1, '162636465615255513335302224262012141611020304050'),

  /// A journey.
  journey(2, '564565345413330222325211416150'),

  /// A floppy.
  floppy(1, '06162636465666056504640363021222324252620111516100103050');

  const SpectrumPixelPicture(this._step, this._squares);

  // How many frames one square of a row comes after the one before it, and the
  // squares as pairs of column and row, from the foot up.
  final int _step;
  final String _squares;
}
