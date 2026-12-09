import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/sign/presentation/sign_controller.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/features/sign/presentation/stamp_text_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SignOpening extends ConsumerStatefulWidget {
  const new({
    required this.detail,
    required this.startPage,
    required this.stamp,
    required this.child,
    super.key,
  });

  final DocumentDetail detail;
  final String? startPage;
  final bool stamp;
  final Widget child;

  @override
  ConsumerState<SignOpening> createState() => _SignOpeningState();
}

class _SignOpeningState extends ConsumerState<SignOpening> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  Future<void> _open() async {
    final pages = widget.detail.pages;
    final controller = ref.read(
      signControllerProvider(widget.detail.document.id).notifier,
    );
    final index = pages.indexWhere((page) => page.id == widget.startPage);
    if (index > 0) controller.showPage(index);
    if (!widget.stamp || pages.isEmpty) return;
    final pageId = pages[index < 0 ? 0 : index].id;
    final stamp = await StampTextSheet.show(context);
    if (stamp == null || !mounted) return;
    final page = await ref.read(signPageProvider(pageId).future);
    if (page case Ok(:final value)) {
      controller.addText(stamp, pageId, value.aspect);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
