import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final points = [
      (
        l10n.libraryPrivacyNoNetwork,
        l10n.libraryPrivacyNoNetworkDetail,
        Icons.wifi_off_rounded,
        BrickHue.lagoon,
      ),
      (
        l10n.libraryPrivacyNoAccount,
        l10n.libraryPrivacyNoAccountDetail,
        Icons.visibility_off_outlined,
        BrickHue.violet,
      ),
      (
        l10n.libraryPrivacyEncrypted,
        l10n.libraryPrivacyEncryptedDetail,
        Icons.lock_outline_rounded,
        BrickHue.green,
      ),
      (
        l10n.libraryPrivacyExport,
        l10n.libraryPrivacyExportDetail,
        Icons.ios_share_rounded,
        BrickHue.amber,
      ),
      (
        l10n.libraryPrivacyLock,
        l10n.libraryPrivacyLockDetail,
        Icons.fingerprint_rounded,
        BrickHue.cobalt,
      ),
    ];
    return BrickScaffold(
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
          BrickListSection(
            children: [
              for (final (title, detail, icon, hue) in points)
                BrickListItem(
                  title: title,
                  subtitle: detail,
                  icon: icon,
                  hue: hue,
                  showChevron: false,
                ),
            ],
          ),
          BrickListSection(
            header: l10n.libraryAbout,
            children: [
              BrickListItem(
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
