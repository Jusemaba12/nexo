// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statement_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(statementRepository)
final statementRepositoryProvider = StatementRepositoryProvider._();

final class StatementRepositoryProvider
    extends
        $FunctionalProvider<
          StatementRepository,
          StatementRepository,
          StatementRepository
        >
    with $Provider<StatementRepository> {
  StatementRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementRepositoryHash();

  @$internal
  @override
  $ProviderElement<StatementRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StatementRepository create(Ref ref) {
    return statementRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatementRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatementRepository>(value),
    );
  }
}

String _$statementRepositoryHash() =>
    r'3f9bf811445cf6108fb9bbfeaaf9539bbc8c7d8b';

@ProviderFor(statementFilePicker)
final statementFilePickerProvider = StatementFilePickerProvider._();

final class StatementFilePickerProvider
    extends
        $FunctionalProvider<
          StatementFilePicker,
          StatementFilePicker,
          StatementFilePicker
        >
    with $Provider<StatementFilePicker> {
  StatementFilePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementFilePickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementFilePickerHash();

  @$internal
  @override
  $ProviderElement<StatementFilePicker> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StatementFilePicker create(Ref ref) {
    return statementFilePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatementFilePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatementFilePicker>(value),
    );
  }
}

String _$statementFilePickerHash() =>
    r'c959afa299f63fd881955d9830bda12ce7921d1c';
