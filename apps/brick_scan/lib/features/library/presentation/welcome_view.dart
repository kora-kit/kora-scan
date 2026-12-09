import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeView extends ConsumerWidget {
  const new({required this.onPrivacy, super.key});

  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return BrickScaffold(
      primaryAction: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrickButton(
            label: l10n.libraryWelcomeStart,
            expand: true,
            onPressed: () => ref.read(libraryWelcomeProvider.notifier).done(),
          ),
          SizedBox(height: tokens.spacing.xs),
          BrickButton(
            label: l10n.libraryWelcomePrivacy,
            variant: BrickButtonVariant.quiet,
            expand: true,
            onPressed: onPrivacy,
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(height: tokens.spacing.xl),
          const Center(
            child: BrickIllustration(
              icon: Icons.document_scanner_rounded,
              vivid: true,
            ),
          ),
          SizedBox(height: tokens.spacing.lg),
          Semantics(
            header: true,
            child: Text(
              l10n.libraryWelcomeTitle,
              textAlign: TextAlign.center,
              style: tokens.typography.title1.copyWith(
                color: tokens.colors.onSurface,
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.sm),
          Text(
            l10n.libraryWelcomeLead,
            textAlign: TextAlign.center,
            style: tokens.typography.body.copyWith(color: tokens.colors.muted),
          ),
          SizedBox(height: tokens.spacing.lg),
          BrickListSection(
            children: [
              BrickListItem(
                title: l10n.libraryWelcomeOffline,
                subtitle: l10n.libraryWelcomeOfflineDetail,
                icon: Icons.wifi_off_rounded,
                hue: BrickHue.lagoon,
                showChevron: false,
              ),
              BrickListItem(
                title: l10n.libraryWelcomeEncrypted,
                subtitle: l10n.libraryWelcomeEncryptedDetail,
                icon: Icons.lock_outline_rounded,
                hue: BrickHue.green,
                showChevron: false,
              ),
              BrickListItem(
                title: l10n.libraryWelcomeFree,
                subtitle: l10n.libraryWelcomeFreeDetail,
                icon: Icons.volunteer_activism_outlined,
                hue: BrickHue.violet,
                showChevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
