import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/presentation/found_controller.dart';
import 'package:brick_scan/features/text/presentation/found_page.dart';
import 'package:brick_scan/features/text/presentation/text_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return BrickScaffold(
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
      body: BrickAsyncView<List<FoundMatch>>(
        state: switch (found) {
          AsyncData(value: Ok(:final value)) => BrickLoaded(value),
          AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
          AsyncError() => const BrickLoadFailed(
            TextUnexpected('app.unexpected'),
          ),
          AsyncLoading() => const BrickLoading(),
        },
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => Padding(
          padding: EdgeInsets.all(context.brick.spacing.md),
          child: FoundPage(matches: value, focused: focused),
        ),
        empty: (_) => BrickEmptyState(
          icon: Icons.search_off,
          title: l10n.foundNothingTitle,
          message: l10n.foundNothingMessage,
        ),
        error: (_, failure) => BrickEmptyState(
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
    final tokens = context.brick;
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
              child: BrickButton(
                label: l10n.foundPrevious,
                variant: BrickButtonVariant.secondary,
                expand: true,
                onPressed: onPrevious,
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            Expanded(
              child: BrickButton(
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
