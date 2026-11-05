import 'package:nexo/features/settings/domain/entities/appearance.dart';
import 'package:nexo/features/settings/domain/repositories/appearance_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Apariencia en memoria, para los tests.
class InMemoryAppearanceRepository implements AppearanceRepository {
  InMemoryAppearanceRepository({Appearance? initial}) : _stored = initial;

  Appearance? _stored;

  @override
  Result<Appearance?> read() => Ok<Appearance?>(_stored);

  @override
  Future<Result<void>> save(Appearance appearance) async {
    _stored = appearance;
    return ok;
  }
}
