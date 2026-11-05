import 'package:nexo/features/settings/application/use_cases/read_appearance_use_case.dart';
import 'package:nexo/features/settings/application/use_cases/save_appearance_use_case.dart';
import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'appearance_provider.g.dart';

/// Apariencia actual de la app. Cambia en cuanto se guarda.
@Riverpod(keepAlive: true)
class AppearanceController extends _$AppearanceController {
  @override
  Appearance build() => ref.watch(readAppearanceUseCaseProvider).call();

  Future<Result<void>> select(Appearance appearance) async {
    final Result<void> result = await ref
        .read(saveAppearanceUseCaseProvider)
        .call(appearance);
    if (result.isOk) state = appearance;
    return result;
  }
}
