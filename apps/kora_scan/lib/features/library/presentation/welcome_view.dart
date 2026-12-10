import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/library/presentation/library_controllers.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeView extends ConsumerWidget {
  const new({required this.onPrivacy, super.key});

  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return KoraScaffold(
      primaryAction: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KoraButton(
            label: l10n.libraryWelcomeStart,
            expand: true,
            onPressed: () => ref.read(libraryWelcomeProvider.notifier).done(),
          ),
          SizedBox(height: tokens.spacing.xs),
          KoraButton(
            label: l10n.libraryWelcomePrivacy,
            variant: KoraButtonVariant.quiet,
            expand: true,
            onPressed: onPrivacy,
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(height: tokens.spacing.xl),
          const Center(
            child: KoraIllustration(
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
          KoraListSection(
            children: [
              KoraListItem(
                title: l10n.libraryWelcomeOffline,
                subtitle: l10n.libraryWelcomeOfflineDetail,
                icon: Icons.wifi_off_rounded,
                hue: KoraHue.lagoon,
                showChevron: false,
              ),
              KoraListItem(
                title: l10n.libraryWelcomeEncrypted,
                subtitle: l10n.libraryWelcomeEncryptedDetail,
                icon: Icons.lock_outline_rounded,
                hue: KoraHue.green,
                showChevron: false,
              ),
              KoraListItem(
                title: l10n.libraryWelcomeFree,
                subtitle: l10n.libraryWelcomeFreeDetail,
                icon: Icons.volunteer_activism_outlined,
                hue: KoraHue.violet,
                showChevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
