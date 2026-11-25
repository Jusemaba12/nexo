import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo/features/account/application/use_cases/avatar_use_case.dart';
import 'package:nexo/features/account/domain/failures/account_failures.dart';
import 'package:nexo/features/account/domain/repositories/avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/di/avatar_providers.dart';
import 'package:nexo/features/account/infrastructure/repositories/in_memory_avatar_repository.dart';
import 'package:nexo/features/account/infrastructure/services/file_avatar_image_picker.dart';
import 'package:nexo/features/account/presentation/widgets/profile_photo.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/navigation/nexo_drawer.dart';

import '../../helpers/app_harness.dart';

/// Selector de prueba: devuelve lo que se le diga, sin abrir la galería.
class _FakePicker implements AvatarImagePicker {
  Result<Uint8List?> next = const Ok<Uint8List?>(null);
  int calls = 0;

  @override
  Future<Result<Uint8List?>> pick() async {
    calls++;
    return next;
  }
}

/// PNG de [width] × [height] de un solo color.
Future<Uint8List> _png({required int width, required int height}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF3366FF),
  );
  final ui.Image image = await recorder.endRecording().toImage(width, height);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<ui.Size> _size(Uint8List png) async {
  final ui.Codec codec = await ui.instantiateImageCodec(png);
  final ui.Image image = (await codec.getNextFrame()).image;
  return ui.Size(image.width.toDouble(), image.height.toDouble());
}

/// Fotos de verdad (no el avatar por defecto) dentro de [scope].
Finder _photos(Finder scope) => find.descendant(
  of: scope,
  matching: find.byType(Image, skipOffstage: false),
);

void main() {
  group('reducir la foto', () {
    testWidgets('una foto grande queda en 512 px por el lado más largo', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() async {
        final Uint8List wide = await _png(width: 1600, height: 900);
        expect(
          await _size(await resizeToPng(bytes: wide)),
          const ui.Size(512, 288),
        );
        final Uint8List tall = await _png(width: 600, height: 1200);
        expect(
          await _size(await resizeToPng(bytes: tall)),
          const ui.Size(256, 512),
        );
        final Uint8List small = await _png(width: 100, height: 80);
        expect(
          await _size(await resizeToPng(bytes: small)),
          const ui.Size(100, 80),
        );
      });
    });

    testWidgets('lo que no es una imagen da InvalidImageFailure', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() async {
        await expectLater(
          resizeToPng(bytes: Uint8List.fromList(<int>[1, 2, 3, 4, 5])),
          throwsA(isA<InvalidImageFailure>()),
        );
      });
    });
  });

  group('caso de uso', () {
    late _FakePicker picker;
    late InMemoryAvatarRepository repository;
    late ProviderContainer container;

    setUp(() {
      picker = _FakePicker();
      repository = InMemoryAvatarRepository();
      container = ProviderContainer.test(
        overrides: <Override>[
          avatarImagePickerProvider.overrideWithValue(picker),
          avatarRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    test('elegir guarda, cancelar no cambia nada y quitar la borra', () async {
      final AvatarUseCase useCase = container.read(avatarUseCaseProvider);
      final Uint8List png = Uint8List.fromList(<int>[9, 9, 9]);
      picker.next = Ok<Uint8List?>(png);
      expect((await useCase.change()).valueOrNull, png);
      expect((await repository.read()).valueOrNull, png);

      picker.next = const Ok<Uint8List?>(null);
      expect((await useCase.change()).valueOrNull, isNull);
      expect((await repository.read()).valueOrNull, png);

      picker.next = const Err<Uint8List?>(InvalidImageFailure());
      expect(await useCase.change(), isA<Err<Uint8List?>>());
      expect((await repository.read()).valueOrNull, png);

      await useCase.remove();
      expect((await repository.read()).valueOrNull, isNull);
    });
  });

  testWidgets('la foto se elige en el perfil y se ve a la vez en Inicio y '
      'en el menú; al quitarla vuelve la de por defecto', (
    WidgetTester tester,
  ) async {
    final _FakePicker picker = _FakePicker();
    final Uint8List png = (await tester.runAsync(
      () => _png(width: 64, height: 64),
    ))!;
    await pumpUnlockedApp(
      tester,
      overrides: <Override>[
        avatarImagePickerProvider.overrideWithValue(picker),
      ],
    );
    final Finder homePhoto = find.byType(ProfilePhoto).first;
    expect(_photos(homePhoto), findsNothing);

    // Tocar la foto de Inicio abre el perfil.
    await tester.tap(homePhoto);
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Quitar foto'), findsNothing);

    // Cancelar no cambia nada.
    await tester.tap(find.text('Elegir foto'));
    await tester.pumpAndSettle();
    expect(picker.calls, 1);
    expect(find.text('Foto actualizada'), findsNothing);

    // Una imagen ilegible avisa.
    picker.next = const Err<Uint8List?>(InvalidImageFailure());
    await tester.tap(find.text('Elegir foto'));
    await tester.pumpAndSettle();
    expect(
      find.text('No se pudo leer esa imagen. Prueben con otra foto.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    picker.next = Ok<Uint8List?>(png);
    await tester.tap(find.text('Elegir foto'));
    await tester.pumpAndSettle();
    expect(find.text('Foto actualizada'), findsOneWidget);
    expect(find.text('Cambiar foto'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(_photos(find.byType(ProfilePhoto).first), findsOneWidget);
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    expect(
      _photos(
        find.descendant(
          of: find.byType(NexoDrawer),
          matching: find.byType(ProfilePhoto),
        ),
      ),
      findsOneWidget,
    );

    // Quitarla desde el perfil deja el avatar por defecto en todas partes.
    await tester.tap(find.text('Su perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitar foto'));
    await tester.pumpAndSettle();
    expect(find.text('Foto quitada'), findsOneWidget);
    expect(find.text('Elegir foto'), findsOneWidget);
    await tester.tap(find.byTooltip('Atrás'));
    await tester.pumpAndSettle();
    expect(_photos(find.byType(ProfilePhoto).first), findsNothing);
  });
}
