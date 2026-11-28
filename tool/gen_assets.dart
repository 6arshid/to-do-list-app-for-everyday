// Derives raster assets from the brand files in assets/branding/, which are
// the source of truth and are never redrawn here.
//
//   dart run tool/gen_assets.dart
//
// Writes into assets/branding/generated/:
//   splash_icon.png            the app icon at 96 dp (384 px at 4x)
//   splash_icon_android12.png  the same, centred on the 288 dp Android 12 canvas
//   tray_icon.ico              a multi-size icon for the Windows tray
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  const source = 'assets/branding/app_icon.png';
  const outDir = 'assets/branding/generated';

  final icon = img.decodePng(File(source).readAsBytesSync());
  if (icon == null) {
    stderr.writeln('Could not read $source');
    exit(1);
  }
  Directory(outDir).createSync(recursive: true);

  img.Image resized(int size) => img.copyResize(
        icon,
        width: size,
        height: size,
        interpolation: img.Interpolation.average,
      );

  // Splash: the icon at 96 dp. flutter_native_splash reads the file as 4x.
  final splash = resized(384);
  File('$outDir/splash_icon.png').writeAsBytesSync(img.encodePng(splash));

  // Android 12+ draws the splash icon on a 288 dp canvas and masks it to the
  // centre circle; a 96 dp icon in the middle keeps the same size as above.
  final canvas = img.Image(width: 1152, height: 1152, numChannels: 4);
  img.compositeImage(canvas, splash, dstX: 384, dstY: 384);
  File('$outDir/splash_icon_android12.png')
      .writeAsBytesSync(img.encodePng(canvas));

  // Windows tray icon, every size the shell may ask for.
  final sizes = [16, 20, 24, 32, 40, 48, 64, 256];
  final ico = img.IcoEncoder().encodeImages([for (final s in sizes) resized(s)]);
  File('$outDir/tray_icon.ico').writeAsBytesSync(ico);

  stdout.writeln('Wrote splash_icon.png, splash_icon_android12.png and '
      'tray_icon.ico to $outDir');
}
