import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kora_scan/app/clock.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/sign/data/sign_providers.dart';
import 'package:kora_scan/features/sign/domain/saved_signature.dart';
import 'package:kora_scan/features/sign/domain/sign_failure.dart';
import 'package:kora_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class StampTextSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<TextStamp?> show(BuildContext context) =>
      KoraBottomSheet.show<TextStamp>(
        context: context,
        title: AppLocalizations.of(context).stampTitle,
        builder: (_) => const StampTextSheet(),
      );

  @override
  ConsumerState<StampTextSheet> createState() => _StampTextSheetState();
}

class _StampTextSheetState extends ConsumerState<StampTextSheet> {
  final _text = TextEditingController();
  SignFailure? _failure;
  bool _working = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _today() {
    final locale = Localizations.localeOf(context).toLanguageTag();
    _text.text = DateFormat.yMd(locale).format(ref.read(clockProvider)());
    setState(() => _failure = null);
  }

  Future<void> _place() async {
    final text = _text.text.trim();
    if (text.isEmpty || text.characters.length > maxStampCharacters) {
      setState(() => _failure = const SignTextTooLong());
      return;
    }
    setState(() => _working = true);
    final made = await ref.read(signRepositoryProvider).stamp(text);
    if (!mounted) return;
    switch (made) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        setState(() {
          _working = false;
          _failure = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraInput(
          label: l10n.stampText,
          hint: l10n.stampHint,
          controller: _text,
          errorText: failure == null ? null : l10n.signFailure(failure),
          onChanged: (_) => setState(() => _failure = null),
        ),
        SizedBox(height: spacing.sm),
        KoraButton(
          label: l10n.stampToday,
          icon: Icons.event_outlined,
          variant: KoraButtonVariant.quiet,
          onPressed: _working ? null : _today,
        ),
        SizedBox(height: spacing.md),
        KoraButton(
          label: l10n.stampPlace,
          expand: true,
          onPressed: _working ? null : _place,
        ),
      ],
    );
  }
}
