import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final points = [
      (
        l10n.libraryPrivacyNoNetwork,
        l10n.libraryPrivacyNoNetworkDetail,
        Icons.wifi_off_rounded,
        KoraHue.lagoon,
      ),
      (
        l10n.libraryPrivacyNoAccount,
        l10n.libraryPrivacyNoAccountDetail,
        Icons.visibility_off_outlined,
        KoraHue.violet,
      ),
      (
        l10n.libraryPrivacyEncrypted,
        l10n.libraryPrivacyEncryptedDetail,
        Icons.lock_outline_rounded,
        KoraHue.green,
      ),
      (
        l10n.libraryPrivacyExport,
        l10n.libraryPrivacyExportDetail,
        Icons.ios_share_rounded,
        KoraHue.amber,
      ),
      (
        l10n.libraryPrivacyLock,
        l10n.libraryPrivacyLockDetail,
        Icons.fingerprint_rounded,
        KoraHue.cobalt,
      ),
    ];
    return KoraScaffold(
      title: l10n.libraryPrivacyTitle,
      largeTitle: true,
      body: ListView(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.md),
            child: Text(
              l10n.libraryPrivacyLead,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.muted,
              ),
            ),
          ),
          KoraListSection(
            children: [
              for (final (title, detail, icon, hue) in points)
                KoraListItem(
                  title: title,
                  subtitle: detail,
                  icon: icon,
                  hue: hue,
                  showChevron: false,
                ),
            ],
          ),
          KoraListSection(
            header: l10n.libraryAbout,
            children: [
              KoraListItem(
                title: l10n.libraryLicences,
                subtitle: l10n.libraryLicencesDetail,
                icon: Icons.article_outlined,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
