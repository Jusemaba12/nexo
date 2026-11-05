// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_member_use_case.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(inviteMemberUseCase)
final inviteMemberUseCaseProvider = InviteMemberUseCaseProvider._();

final class InviteMemberUseCaseProvider
    extends
        $FunctionalProvider<
          InviteMemberUseCase,
          InviteMemberUseCase,
          InviteMemberUseCase
        >
    with $Provider<InviteMemberUseCase> {
  InviteMemberUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inviteMemberUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inviteMemberUseCaseHash();

  @$internal
  @override
  $ProviderElement<InviteMemberUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InviteMemberUseCase create(Ref ref) {
    return inviteMemberUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InviteMemberUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InviteMemberUseCase>(value),
    );
  }
}

String _$inviteMemberUseCaseHash() =>
    r'9dbbe3f4921cb2f22935fdaaa1090b912d329fa5';
