import 'package:brick_scan/features/document_view/domain/zoom.dart';
import 'package:brick_scan/features/documents/presentation/page_look_text.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LookPageView extends StatelessWidget {
  const new({required this.editor, super.key});

  final LookEditorState editor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final matrix = editor.matrix;
    final picture = Image.memory(
      editor.shown.image,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    return Semantics(
      image: true,
      label: l10n.lookEditorPage(
        editor.page.position + 1,
        l10n.pageLook(editor.look),
        editor.adjustment.brightness,
        editor.adjustment.contrast,
      ),
      value: editor.rendering ? l10n.lookEditorRendering : null,
      child: InteractiveViewer(
        maxScale: maxPixelZoom,
        child: Padding(
          padding: EdgeInsets.all(spacing.sm),
          child: SizedBox.expand(
            child: matrix == null
                ? picture
                : ColorFiltered(
                    colorFilter: ColorFilter.matrix(matrix),
                    child: picture,
                  ),
          ),
        ),
      ),
    );
  }
}
