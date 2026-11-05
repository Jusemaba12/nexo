import 'package:nexo/features/auth/domain/entities/lock_settings.dart';
import 'package:nexo/features/auth/domain/repositories/lock_repository.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_lock_settings_use_case.g.dart';

class ReadLockSettingsUseCase {
  const ReadLockSettingsUseCase({required this._repository});

  final LockRepository _repository;

  Future<Result<LockSettings>> call() => _repository.read();
}

@Riverpod(keepAlive: true)
ReadLockSettingsUseCase readLockSettingsUseCase(Ref ref) =>
    ReadLockSettingsUseCase(repository: ref.watch(lockRepositoryProvider));
