import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/export/presentation/page_thumb.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

const _viewerHeightShare = 0.6;
const _viewerMaxZoom = 5.0;

typedef ViewedPage = ({String pageId, String label});

class PageViewerSheet extends StatefulWidget {
  const new({
    required this.pages,
    required this.initial,
    this.chooseLabel,
    super.key,
  });

  final List<ViewedPage> pages;
  final int initial;
  final String? chooseLabel;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required List<ViewedPage> pages,
    required int initial,
    String? chooseLabel,
  }) async {
    final chosen = await KoraBottomSheet.show<bool>(
      context: context,
      title: title,
      closeLabel: AppLocalizations.of(context).exportViewerClose,
      builder: (_) => PageViewerSheet(
        pages: pages,
        initial: initial,
        chooseLabel: chooseLabel,
      ),
    );
    return chosen ?? false;
  }

  @override
  State<PageViewerSheet> createState() => _PageViewerSheetState();
}

class _PageViewerSheetState extends State<PageViewerSheet> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final height = MediaQuery.sizeOf(context).height;
    final chooseLabel = widget.chooseLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height * _viewerHeightShare,
          child: PageView(
            controller: _controller,
            onPageChanged: (index) => setState(() => _index = index),
            children: [
              for (final page in widget.pages) _ZoomablePage(page: page),
            ],
          ),
        ),
        SizedBox(height: spacing.sm),
        Text(
          l10n.exportViewerPosition(_index + 1, widget.pages.length),
          textAlign: TextAlign.center,
          style: context.kora.typography.footnote.copyWith(
            color: context.kora.colors.muted,
          ),
        ),
        if (chooseLabel != null) ...[
          SizedBox(height: spacing.md),
          KoraButton(
            label: chooseLabel,
            icon: Icons.check_rounded,
            expand: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ],
    );
  }
}

class _ZoomablePage extends ConsumerWidget {
  const new({required this.page});

  final ViewedPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref
        .watch(toolPageImageProvider(page.pageId, viewerSide))
        .value;
    return Semantics(
      image: true,
      label: page.label,
      child: InteractiveViewer(
        maxScale: _viewerMaxZoom,
        child: bytes == null
            ? const KoraSkeleton()
            : Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true),
      ),
    );
  }
}
