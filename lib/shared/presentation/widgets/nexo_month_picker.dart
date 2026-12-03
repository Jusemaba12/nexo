import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexo/shared/configurations/language/app_localizations.dart';
import 'package:nexo/shared/configurations/theme/nexo_colors.dart';
import 'package:nexo/shared/configurations/theme/nexo_sizes.dart';
import 'package:nexo/shared/configurations/theme/nexo_typography.dart';
import 'package:nexo/shared/presentation/extensions/build_context_extension.dart';
import 'package:nexo/shared/presentation/widgets/nexo_bottom_sheet.dart';
import 'package:nexo/shared/presentation/widgets/nexo_grouped_list.dart';

/// El mes que se ve, como botón de la barra de una pestaña que abre el
/// selector de meses (Movimientos, Análisis).
class NexoMonthButton extends StatelessWidget {
  const NexoMonthButton({super.key, required this.month, required this.onTap});

  /// Primer día del mes.
  final DateTime month;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NexoColors colors = context.colors;
    final BorderRadius radius = BorderRadius.circular(NexoSizes.radiusAvatar);
    final String label = toBeginningOfSentenceCase(
      DateFormat('MMMM', context.l10n.localeName).format(month),
    );
    return Material(
      color: colors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NexoSizes.gap),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: NexoTypography.label.copyWith(
                    fontSize: 13,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  LucideIcons.chevronDown,
                  size: 14,
                  color: colors.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre la lista de [months] («Noviembre 2026») con [selected] marcado y
/// devuelve el elegido, o nulo si se cierra sin elegir.
Future<DateTime?> showNexoMonthPicker(
  BuildContext context, {
  required List<DateTime> months,
  required DateTime selected,
}) {
  final AppLocalizations l10n = context.l10n;
  return showNexoBottomSheet<DateTime>(
    context: context,
    title: l10n.activityChooseMonth,
    child: Builder(
      builder: (BuildContext context) => NexoGroupedList(
        children: <Widget>[
          for (final DateTime m in months)
            NexoListRow(
              title: toBeginningOfSentenceCase(
                DateFormat('MMMM y', l10n.localeName).format(m),
              ),
              showChevron: false,
              trailing: m == selected ? const NexoCheckMark() : null,
              onTap: () => Navigator.of(context).pop(m),
            ),
        ],
      ),
    ),
  );
}

/// Visto de la opción elegida en un selector.
class NexoCheckMark extends StatelessWidget {
  const NexoCheckMark({super.key});

  @override
  Widget build(BuildContext context) =>
      Icon(LucideIcons.check, size: 18, color: context.colors.secondary);
}
