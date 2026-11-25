import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';

/// Encabezado de la pantalla del PIN (pantalla 1 del Figma): dos anillos
/// tenues, la foto de perfil en un círculo lavanda de 150 y, alrededor, la
/// caja fuerte, la moneda, los billetes y el cupón en 3D. Se dibuja sobre el
/// lienzo del Figma (375 × 380) y se escala a [height].
class PinHero extends StatelessWidget {
  const PinHero({super.key, required this.height});

  final double height;

  static const double _width = 375;
  static const double _canvas = 380;

  /// Centro del avatar en el Figma.
  static const Offset _center = Offset(187.5, 202);

  static const String _dir = 'assets/figma/illustrations';

  /// Ilustraciones del encabezado y de Inicio (que se abre justo después),
  /// para precargarlas.
  static const List<String> illustrations = <String>[
    '$_dir/safe.png',
    '$_dir/coin.png',
    '$_dir/cash.png',
    '$_dir/ticket.png',
    '$_dir/wallet.png',
    '$_dir/receipt.png',
  ];

  /// Las carga en la caché de imágenes para que no aparezcan de golpe.
  static Future<void> precache(BuildContext context) =>
      Future.wait(<Future<void>>[
        for (final String path in illustrations)
          precacheImage(AssetImage(path), context),
      ]);

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    Widget ring({required double size, required double opacity}) => Positioned(
      left: _center.dx - size / 2,
      top: _center.dy - size / 2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            stops: const <double>[0.83854, 1],
            colors: <Color>[
              colors.surfaceElevated.withValues(alpha: 0),
              colors.surfaceElevated.withValues(alpha: opacity),
            ],
          ),
        ),
      ),
    );
    Widget art({
      required String file,
      required double left,
      required double top,
      required double size,
      double turns = 0,
      double opacity = 1,
      double blur = 0,
    }) {
      Widget image = Image.asset('$_dir/$file.png', width: size, height: size);
      if (blur > 0) {
        image = ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: image,
        );
      }
      return Positioned(
        left: left,
        top: top,
        child: Opacity(
          opacity: opacity,
          child: Transform.rotate(angle: turns * 2 * math.pi, child: image),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: FittedBox(
          child: SizedBox(
            width: _width,
            height: _canvas,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                ring(size: 350, opacity: 0.25),
                ring(size: 250, opacity: 0.35),
                art(
                  file: 'ticket',
                  left: -16,
                  top: 37,
                  size: 50,
                  turns: -106.04 / 360,
                  opacity: 0.45,
                  blur: 3,
                ),
                art(
                  file: 'cash',
                  left: 32,
                  top: 254,
                  size: 46,
                  turns: -72.96 / 360,
                  opacity: 0.45,
                  blur: 2,
                ),
                art(file: 'safe', left: 24, top: 62, size: 100),
                art(file: 'coin', left: 227, top: 65, size: 60, blur: 1),
                Positioned(
                  left: _center.dx - 75,
                  top: _center.dy - 75,
                  child: ClipOval(
                    child: Container(
                      width: 150,
                      height: 150,
                      color: colors.avatarBackground,
                      child: const ProfilePhoto(size: 150),
                    ),
                  ),
                ),
                art(file: 'cash', left: 222, top: 187, size: 130, turns: -0.25),
                art(
                  file: 'ticket',
                  left: 320,
                  top: 29,
                  size: 93.5,
                  turns: -0.125,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
