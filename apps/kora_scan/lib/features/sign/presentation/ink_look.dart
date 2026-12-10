import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

const KoraColors paperColors = KoraColors.light;

extension InkLook on InkColour {
  Color get onPaper => switch (this) {
    InkColour.black => paperColors.onSurface,
    InkColour.blue => KoraColors.lightFor(KoraAccent.cobalt).primary,
  };

  String label(AppLocalizations l10n) => switch (this) {
    InkColour.black => l10n.signatureInkBlack,
    InkColour.blue => l10n.signatureInkBlue,
  };
}

extension PenWeightLook on PenWeight {
  String label(AppLocalizations l10n) => switch (this) {
    PenWeight.fine => l10n.signaturePadWeightFine,
    PenWeight.medium => l10n.signaturePadWeightMedium,
    PenWeight.bold => l10n.signaturePadWeightBold,
  };
}

class InkChoice extends StatelessWidget {
  const new({required this.selected, required this.onChanged, super.key});

  final InkColour selected;
  final ValueChanged<InkColour>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onChanged = this.onChanged;
    return Wrap(
      spacing: context.kora.spacing.xs,
      runSpacing: context.kora.spacing.xs,
      children: [
        for (final ink in InkColour.values)
          KoraChip(
            label: ink.label(l10n),
            icon: Icons.circle,
            selected: ink == selected,
            onTap: onChanged == null ? null : () => onChanged(ink),
          ),
      ],
    );
  }
}
