import 'package:nexo/features/settings/application/use_cases/read_amount_privacy_use_case.dart';
import 'package:nexo/features/settings/application/use_cases/save_amount_privacy_use_case.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'amount_privacy_provider.g.dart';

/// Si las cifras de Inicio están ocultas (el ojo del encabezado). Cambia
/// al momento y se guarda en el teléfono; si no se puede guardar, vale
/// hasta cerrar la app.
@Riverpod(keepAlive: true)
class AmountPrivacyController extends _$AmountPrivacyController {
  @override
  bool build() => ref.watch(readAmountPrivacyUseCaseProvider).call();

  Future<Result<void>> toggle() {
    state = !state;
    return ref.read(saveAmountPrivacyUseCaseProvider).call(hidden: state);
  }
}
