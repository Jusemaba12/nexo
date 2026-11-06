import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nexo/features/auth/infrastructure/di/auth_providers.dart';
import 'package:nexo/features/household/application/use_cases/invite_member_use_case.dart';
import 'package:nexo/features/household/domain/entities/household.dart';
import 'package:nexo/features/household/domain/entities/household_invitation.dart';
import 'package:nexo/features/household/domain/entities/household_member.dart';
import 'package:nexo/features/household/domain/services/household_name.dart';
import 'package:nexo/features/household/domain/services/invitation_code.dart';
import 'package:nexo/features/household/presentation/helpers/household_messages.dart';
import 'package:nexo/features/household/presentation/providers/household/household_provider.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/domain/failures/failure.dart';
import 'package:nexo/shared/domain/result.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_button.dart';
import 'package:nexo/shared/presentation/widgets/nexo_card.dart';
import 'package:nexo/shared/presentation/widgets/nexo_text_edit_sheet.dart';

/// Ajustes → Hogar: nombre (se puede cambiar), miembros y, si cabe alguien
/// más, invitarlo.
class HouseholdSettings extends ConsumerWidget {
  const HouseholdSettings({super.key});

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: NexoSizes.cardPadding,
    vertical: 4,
  );

  /// Por ahora el hogar es de dos personas (§3).
  static const int _memberLimit = 2;

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Result<HouseholdInvitation> result = await ref
        .read(inviteMemberUseCaseProvider)
        .call();
    if (!context.mounted) return;
    switch (result) {
      case Ok<HouseholdInvitation>(:final HouseholdInvitation value):
        await showNexoBottomSheet<void>(
          context: context,
          title: l10n.householdInviteTitle,
          child: _InvitationSheet(invitation: value),
        );
        // Al cerrar, por si ya se unió.
        await ref.read(householdControllerProvider.notifier).refresh();
      case Err<HouseholdInvitation>(:final Failure failure):
        messenger.showSnackBar(
          SnackBar(
            content: Text(householdFailureMessage(l10n, failure: failure)),
          ),
        );
    }
  }

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref, {
    required String current,
  }) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool saved = await showTextEditSheet(
      context: context,
      title: l10n.householdRenameTitle,
      label: l10n.householdNameLabel,
      initialValue: current,
      maxLength: householdNameMaxLength,
      emptyMessage: l10n.householdErrorName,
      onSave: (String name) async {
        final Result<void> result = await ref
            .read(householdControllerProvider.notifier)
            .rename(name);
        return switch (result) {
          Ok<void>() => null,
          Err<void>(:final Failure failure) => householdFailureMessage(
            l10n,
            failure: failure,
          ),
        };
      },
    );
    if (saved) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.householdRenamed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Household? household = ref.watch(householdControllerProvider).value;
    if (household == null) return const SizedBox.shrink();
    final String? me = ref.watch(authRepositoryProvider).userId;
    final bool canInvite =
        ref.watch(inviteMemberUseCaseProvider).isAvailable &&
        household.members.length < _memberLimit;
    return NexoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.home_outlined),
            title: Text(household.name),
            subtitle: Text(
              l10n.householdMembersCount(household.members.length),
            ),
            trailing: Icon(
              Icons.edit_outlined,
              semanticLabel: l10n.householdRenameTitle,
            ),
            onTap: () => _rename(context, ref, current: household.name),
          ),
          for (final HouseholdMember member in household.members)
            ListTile(
              contentPadding: _tilePadding,
              leading: const Icon(Icons.person_outline_rounded),
              title: Text(_memberName(l10n, member: member, me: me)),
              subtitle: Text(
                member.role == HouseholdRole.owner
                    ? l10n.householdRoleOwner
                    : l10n.householdRoleMember,
              ),
            ),
          if (canInvite)
            ListTile(
              contentPadding: _tilePadding,
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: Text(l10n.householdInvite),
              subtitle: Text(l10n.householdInviteHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _invite(context, ref),
            ),
        ],
      ),
    );
  }

  String _memberName(
    AppLocalizations l10n, {
    required HouseholdMember member,
    required String? me,
  }) {
    final String name = member.displayName.isEmpty
        ? l10n.householdMemberUnnamed
        : member.displayName;
    return member.userId == me ? l10n.householdMemberYou(name) : name;
  }
}

/// El código, cuándo caduca y cómo pasarlo.
class _InvitationSheet extends StatelessWidget {
  const _InvitationSheet({required this.invitation});

  final HouseholdInvitation invitation;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NexoColors colors = context.colors;
    final String code = formatInvitationCode(invitation.code);
    final String until = DateFormat.MMMMd(l10n.localeName)
        .add_jm()
        .format(invitation.expiresAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.householdInviteMessage,
          style: NexoTypography.text.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        NexoCard(
          elevated: true,
          child: Semantics(
            label: l10n.householdInviteCodeLabel(code),
            excludeSemantics: true,
            child: Text(
              code,
              textAlign: TextAlign.center,
              style: NexoTypography.amount.copyWith(
                color: colors.textPrimary,
                letterSpacing: 4,
              ),
            ),
          ),
        ),
        const SizedBox(height: NexoSizes.gap),
        Text(
          l10n.householdInviteExpires(until),
          textAlign: TextAlign.center,
          style: NexoTypography.listRow.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: NexoSizes.blockGap),
        NexoPrimaryButton(
          label: l10n.householdInviteCopy,
          icon: Icons.copy_rounded,
          onPressed: () async {
            final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
              context,
            );
            await Clipboard.setData(ClipboardData(text: code));
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.householdInviteCopied)),
            );
          },
        ),
      ],
    );
  }
}
