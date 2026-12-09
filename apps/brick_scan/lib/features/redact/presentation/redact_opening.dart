import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/redact/presentation/redact_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RedactOpening extends ConsumerStatefulWidget {
  const new({
    required this.detail,
    required this.startPage,
    required this.child,
    super.key,
  });

  final DocumentDetail detail;
  final String? startPage;
  final Widget child;

  @override
  ConsumerState<RedactOpening> createState() => _RedactOpeningState();
}

class _RedactOpeningState extends ConsumerState<RedactOpening> {
  @override
  void initState() {
    super.initState();
    final index = widget.detail.pages.indexWhere(
      (page) => page.id == widget.startPage,
    );
    if (index <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(redactControllerProvider(widget.detail.document.id).notifier)
          .showPage(index),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
