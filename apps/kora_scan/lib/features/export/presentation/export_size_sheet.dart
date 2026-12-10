import 'package:kora_scan/features/export/domain/export_request.dart';
import 'package:kora_scan/features/export/domain/size_limit.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

typedef ChosenSize = ({int? bytes});

class ExportSizeSheet extends StatefulWidget {
  const new({required this.initial, super.key});

  final int? initial;

  static Future<ChosenSize?> show(BuildContext context, int? initial) =>
      KoraBottomSheet.show<ChosenSize>(
        context: context,
        title: AppLocalizations.of(context).exportFileSize,
        builder: (_) => ExportSizeSheet(initial: initial),
      );

  @override
  State<ExportSizeSheet> createState() => _ExportSizeSheetState();
}

class _ExportSizeSheetState extends State<ExportSizeSheet> {
  late bool _fit = widget.initial != null;
  late final _field = TextEditingController(
    text: switch (widget.initial) {
      final bytes? when bytes % bytesPerMegabyte == 0 =>
        '${bytes ~/ bytesPerMegabyte}',
      final bytes? => '${bytes / bytesPerMegabyte}',
      null => '',
    },
  );

  SizeLimit get _limit => SizeLimit.parse(_field.text);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _done() {
    final limit = _limit;
    if (!_fit) return Navigator.of(context).pop((bytes: null));
    if (limit case SizeLimitBytes(:final bytes)) {
      Navigator.of(context).pop((bytes: bytes));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final limit = _limit;
    final error = switch (limit) {
      UnreadableSizeLimit() || NoSizeLimit() => l10n.exportSizeLimitUnreadable,
      TooSmallSizeLimit() => l10n.exportSizeLimitTooSmall,
      SizeLimitBytes() => null,
    };
    final ready = !_fit || limit is SizeLimitBytes;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraRadioGroup<bool>(
          options: [
            KoraRadioOption(value: false, title: l10n.exportFullQuality),
            KoraRadioOption(value: true, title: l10n.exportFitUnder),
          ],
          value: _fit,
          onChanged: (fit) => setState(() => _fit = fit),
        ),
        if (_fit) ...[
          SizedBox(height: spacing.md),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final size in readySizeTargets)
                Semantics(
                  label: l10n.exportUnderSize(size.toDouble()),
                  excludeSemantics: true,
                  button: true,
                  selected: _field.text == '$size',
                  child: KoraChip(
                    label: l10n.exportReadySize(size),
                    selected: _field.text == '$size',
                    onTap: () => setState(() => _field.text = '$size'),
                  ),
                ),
            ],
          ),
          SizedBox(height: spacing.md),
          KoraInput(
            label: l10n.exportFitUnderLabel,
            hint: l10n.exportSizeLimitHint,
            controller: _field,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            errorText: _field.text.isEmpty ? null : error,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _done(),
          ),
        ],
        SizedBox(height: spacing.lg),
        KoraButton(
          label: l10n.exportDone,
          expand: true,
          onPressed: ready ? _done : null,
        ),
      ],
    );
  }
}
