import 'package:go_router/go_router.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DocumentTopRow extends StatelessWidget {
  const new({
    required this.title,
    required this.onRename,
    required this.onFind,
    required this.onShare,
    required this.onMore,
    super.key,
  });

  final String title;
  final VoidCallback? onRename;
  final VoidCallback? onFind;
  final VoidCallback? onShare;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xs),
        child: Row(
          children: [
            KoraIconButton(
              icon: Icons.arrow_back_rounded,
              label: l10n.documentBack,
              onPressed: () => context.pop(),
            ),
            Expanded(
              child: _TitleButton(title: title, onRename: onRename),
            ),
            KoraIconButton(
              icon: Icons.search_rounded,
              label: l10n.documentFind,
              onPressed: onFind,
            ),
            KoraIconButton(
              icon: Icons.ios_share_rounded,
              label: l10n.documentShare,
              onPressed: onShare,
            ),
            KoraIconButton(
              icon: Icons.more_horiz_rounded,
              label: l10n.documentMore,
              onPressed: onMore,
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleButton extends StatelessWidget {
  const new({required this.title, required this.onRename});

  final String title;
  final VoidCallback? onRename;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return KoraPressable(
      onTap: onRename,
      onLongPress: () => KoraToast.show(context, message: title),
      semanticLabel: AppLocalizations.of(context).documentTitleRename(title),
      pressStyle: KoraPressStyle.dim,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.xs,
            vertical: tokens.spacing.sm,
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.heading.copyWith(
              color: tokens.colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
