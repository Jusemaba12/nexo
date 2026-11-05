import 'package:nexo/features/account/domain/entities/account_profile.dart';
import 'package:nexo/features/account/domain/repositories/account_repository.dart';
import 'package:nexo/features/account/infrastructure/di/account_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_account_use_case.g.dart';

class ReadAccountUseCase {
  const ReadAccountUseCase({required this._repository});

  final AccountRepository _repository;

  Future<Result<AccountProfile>> call() => _repository.read();
}

@Riverpod(keepAlive: true)
ReadAccountUseCase readAccountUseCase(Ref ref) =>
    ReadAccountUseCase(repository: ref.watch(accountRepositoryProvider));
