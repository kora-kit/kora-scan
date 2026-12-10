import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/features/sign/presentation/ink_look.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class SignaturePadControls extends StatelessWidget {
  const new({
    required this.empty,
    required this.saving,
    required this.weight,
    required this.ink,
    required this.onCancel,
    required this.onClear,
    required this.onUndo,
    required this.onWeight,
    required this.onInk,
    required this.onUseOnce,
    required this.onSave,
    super.key,
  });

  final bool empty;
  final bool saving;
  final PenWeight weight;
  final InkColour ink;
  final VoidCallback onCancel;
  final VoidCallback onClear;
  final VoidCallback onUndo;
  final ValueChanged<PenWeight> onWeight;
  final ValueChanged<InkColour> onInk;
  final VoidCallback onUseOnce;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(width: context.kora.spacing.xs);
    final ready = !empty && !saving;
    return Row(
      children: [
        KoraIconButton(
          icon: Icons.close_rounded,
          label: l10n.signaturePadCancel,
          onPressed: saving ? null : onCancel,
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                KoraIconButton(
                  icon: Icons.delete_sweep_outlined,
                  label: l10n.signaturePadClear,
                  onPressed: ready ? onClear : null,
                ),
                KoraIconButton(
                  icon: Icons.undo_rounded,
                  label: l10n.signaturePadUndo,
                  onPressed: ready ? onUndo : null,
                ),
                for (final choice in PenWeight.values) ...[
                  gap,
                  KoraChip(
                    label: choice.label(l10n),
                    selected: choice == weight,
                    onTap: saving ? null : () => onWeight(choice),
                  ),
                ],
                for (final choice in InkColour.values) ...[
                  gap,
                  KoraChip(
                    label: choice.label(l10n),
                    icon: Icons.circle,
                    selected: choice == ink,
                    onTap: saving ? null : () => onInk(choice),
                  ),
                ],
                gap,
                KoraButton(
                  label: l10n.signaturePadOnce,
                  variant: KoraButtonVariant.quiet,
                  size: KoraButtonSize.small,
                  onPressed: ready ? onUseOnce : null,
                ),
              ],
            ),
          ),
        ),
        gap,
        KoraButton(
          label: l10n.signaturePadKeep,
          size: KoraButtonSize.small,
          loading: saving,
          onPressed: ready ? onSave : null,
        ),
      ],
    );
  }
}
