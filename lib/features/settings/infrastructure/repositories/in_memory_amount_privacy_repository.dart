import 'package:nexo/features/settings/domain/repositories/amount_privacy_repository.dart';
import 'package:nexo/shared/domain/result.dart';

/// Cifras ocultas o no, en memoria, para los tests.
class InMemoryAmountPrivacyRepository implements AmountPrivacyRepository {
  InMemoryAmountPrivacyRepository({this._hidden = false});

  bool _hidden;

  @override
  Result<bool> read() => Ok<bool>(_hidden);

  @override
  Future<Result<void>> save({required bool hidden}) async {
    _hidden = hidden;
    return ok;
  }
}
