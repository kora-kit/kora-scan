import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/features/documents/domain/scan_page.dart';
import 'package:brick_scan/features/documents/presentation/page_preview.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef PageAction = void Function(ScanPage page);

class PageGrid extends StatelessWidget {
  const new({
    required this.pages,
    required this.states,
    required this.columns,
    required this.onOpen,
    required this.onTools,
    required this.onPinch,
    super.key,
  });

  final List<ScanPage> pages;
  final Map<String, PageReading> states;
  final int columns;
  final PageAction onOpen;
  final PageAction onTools;
  final ValueChanged<int> onPinch;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final single = pages.length == 1;
    return _Pinch(
      onPinch: single ? null : onPinch,
      child: Semantics(
        label: AppLocalizations.of(context).documentPagesLabel,
        container: true,
        child: GridView.builder(
          padding: EdgeInsets.all(spacing.md),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: single ? 1 : columns,
            mainAxisSpacing: spacing.md,
            crossAxisSpacing: spacing.md,
            childAspectRatio: 3 / 4,
          ),
          itemCount: pages.length,
          itemBuilder: (_, index) => _PageTile(
            key: ValueKey(pages[index].id),
            page: pages[index],
            count: pages.length,
            reading: states[pages[index].id],
            onOpen: onOpen,
            onTools: onTools,
          ),
        ),
      ),
    );
  }
}

class _PageTile extends ConsumerWidget {
  const new({
    required this.page,
    required this.count,
    required this.reading,
    required this.onOpen,
    required this.onTools,
    super.key,
  });

  final ScanPage page;
  final int count;
  final PageReading? reading;
  final PageAction onOpen;
  final PageAction onTools;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final number = page.position + 1;
    final preview = ref.watch(pagePreviewProvider(page));
    return BrickPressable(
      onTap: () => onOpen(page),
      onLongPress: () {
        BrickPressable.feedback(BrickHapticKind.impact);
        onTools(page);
      },
      semanticLabel: l10n.documentPageTile(
        number,
        count,
        _textState(l10n, reading),
      ),
      borderRadius: tokens.radius.small,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: tokens.radius.small,
          child: BrickMediaTile(
            placeholderIcon: switch (preview) {
              AsyncData(value: Err()) => Icons.broken_image_outlined,
              _ => Icons.description_outlined,
            },
            image: switch (preview) {
              AsyncData(value: Ok(:final value)) => MemoryImage(value),
              _ => null,
            },
            caption: '$number',
          ),
        ),
      ),
    );
  }
}

String _textState(AppLocalizations l10n, PageReading? reading) =>
    switch (reading) {
      null => l10n.documentPageTextWaiting,
      (state: ReadState.ready, lines: [], page: _) => l10n.documentPageNoText,
      (state: ReadState.ready, lines: _, page: _) => l10n.documentPageTextReady,
      (state: ReadState.failed, lines: _, page: _) =>
        l10n.documentPageTextFailed,
      (state: ReadState.stopped || ReadState.waiting, lines: _, page: _) =>
        l10n.documentPageTextWaiting,
    };

class _Pinch extends StatefulWidget {
  const new({required this.onPinch, required this.child});

  final ValueChanged<int>? onPinch;
  final Widget child;

  @override
  State<_Pinch> createState() => _PinchState();
}

class _PinchState extends State<_Pinch> {
  final _points = <int, Offset>{};
  double? _start;
  double _last = 0;

  static const _step = 1.25;

  double get _spread {
    final points = _points.values.toList();
    return points.length < 2 ? 0 : (points[0] - points[1]).distance;
  }

  void _down(PointerDownEvent event) {
    _points[event.pointer] = event.localPosition;
    if (_points.length == 2) _start = _spread;
  }

  void _move(PointerMoveEvent event) {
    if (!_points.containsKey(event.pointer)) return;
    _points[event.pointer] = event.localPosition;
    if (_points.length == 2) _last = _spread;
  }

  void _up(PointerEvent event) {
    final start = _start;
    if (_points.length == 2 && start != null && start > 0) {
      final ratio = _last / start;
      if (ratio > _step) widget.onPinch?.call(-1);
      if (ratio < 1 / _step) widget.onPinch?.call(1);
      _start = null;
    }
    _points.remove(event.pointer);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: widget.child,
  );
}
