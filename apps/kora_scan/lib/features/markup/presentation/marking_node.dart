import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/markup/domain/marking.dart';
import 'package:kora_scan/features/markup/presentation/markup_controller.dart';
import 'package:kora_scan/features/markup/presentation/markup_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class MarkingNode extends ConsumerWidget {
  const new({
    required this.pageId,
    required this.marking,
    required this.pageSize,
    required this.selected,
    super.key,
  });

  final String pageId;
  final Marking marking;
  final Size pageSize;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final target = context.kora.spacing.minTapTarget;
    final anchor = marking.anchor;
    final controller = ref.read(markupControllerProvider(pageId).notifier);
    return Positioned(
      left: anchor.x * pageSize.width - target / 2,
      top: anchor.y * pageSize.height - target / 2,
      width: target,
      height: target,
      child: IgnorePointer(
        child: Semantics(
          button: true,
          selected: selected,
          label: l10n.markLabel(marking),
          onTap: () {
            controller
              ..useTool(MarkTool.move)
              ..select(marking.id);
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
