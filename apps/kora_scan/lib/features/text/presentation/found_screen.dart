import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/text/domain/text_failure.dart';
import 'package:kora_scan/features/text/presentation/found_controller.dart';
import 'package:kora_scan/features/text/presentation/found_page.dart';
import 'package:kora_scan/features/text/presentation/text_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FoundScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, required this.query, super.key});

  final String documentId;
  final String query;

  @override
  ConsumerState<FoundScreen> createState() => _FoundScreenState();
}

class _FoundScreenState extends ConsumerState<FoundScreen> {
  int _focused = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final found = ref.watch(
      foundMatchesProvider(widget.documentId, widget.query),
    );
    final matches = switch (found) {
      AsyncData(value: Ok(:final value)) => value,
      _ => const <FoundMatch>[],
    };
    final focused = matches.isEmpty ? 0 : _focused.clamp(0, matches.length - 1);
    return KoraScaffold(
      title: l10n.foundTitle(widget.query),
      primaryAction: matches.isEmpty
          ? null
          : _Stepper(
              label: l10n.foundPosition(
                focused + 1,
                matches.length,
                matches[focused].page.position + 1,
              ),
              onPrevious: focused == 0
                  ? null
                  : () => setState(() => _focused = focused - 1),
              onNext: focused == matches.length - 1
                  ? null
                  : () => setState(() => _focused = focused + 1),
            ),
      body: KoraAsyncView<List<FoundMatch>>(
        state: switch (found) {
          AsyncData(value: Ok(:final value)) => KoraLoaded(value),
          AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
          AsyncError() => const KoraLoadFailed(
            TextUnexpected('app.unexpected'),
          ),
          AsyncLoading() => const KoraLoading(),
        },
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => Padding(
          padding: EdgeInsets.all(context.kora.spacing.md),
          child: FoundPage(matches: value, focused: focused),
        ),
        empty: (_) => KoraEmptyState(
          icon: Icons.search_off,
          title: l10n.foundNothingTitle,
          message: l10n.foundNothingMessage,
        ),
        error: (_, failure) => KoraEmptyState(
          icon: Icons.error_outline,
          title: l10n.textFailure(
            failure is TextFailure ? failure : const TextUnexpected('app'),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const new({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: tokens.typography.label.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
        SizedBox(height: tokens.spacing.sm),
        Row(
          children: [
            Expanded(
              child: KoraButton(
                label: l10n.foundPrevious,
                variant: KoraButtonVariant.secondary,
                expand: true,
                onPressed: onPrevious,
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            Expanded(
              child: KoraButton(
                label: l10n.foundNext,
                expand: true,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
