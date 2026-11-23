// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statement_import_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(statementImportUseCase)
final statementImportUseCaseProvider = StatementImportUseCaseProvider._();

final class StatementImportUseCaseProvider
    extends
        $FunctionalProvider<
          StatementImportUseCase,
          StatementImportUseCase,
          StatementImportUseCase
        >
    with $Provider<StatementImportUseCase> {
  StatementImportUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementImportUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementImportUseCaseHash();

  @$internal
  @override
  $ProviderElement<StatementImportUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StatementImportUseCase create(Ref ref) {
    return statementImportUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatementImportUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatementImportUseCase>(value),
    );
  }
}

String _$statementImportUseCaseHash() =>
    r'f112edfebf305c8566db217c5c1fc0a99557cb41';
