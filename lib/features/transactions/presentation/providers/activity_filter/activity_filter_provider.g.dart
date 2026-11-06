// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Filtro de Actividad; se conserva al cambiar de pestaña.

@ProviderFor(ActivityFilterController)
final activityFilterControllerProvider = ActivityFilterControllerProvider._();

/// Filtro de Actividad; se conserva al cambiar de pestaña.
final class ActivityFilterControllerProvider
    extends $NotifierProvider<ActivityFilterController, TransactionFilter> {
  /// Filtro de Actividad; se conserva al cambiar de pestaña.
  ActivityFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityFilterControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityFilterControllerHash();

  @$internal
  @override
  ActivityFilterController create() => ActivityFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionFilter>(value),
    );
  }
}

String _$activityFilterControllerHash() =>
    r'a8099219644d0540ffe6a0d8414e94d9c5030055';

/// Filtro de Actividad; se conserva al cambiar de pestaña.

abstract class _$ActivityFilterController extends $Notifier<TransactionFilter> {
  TransactionFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionFilter, TransactionFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionFilter, TransactionFilter>,
              TransactionFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
