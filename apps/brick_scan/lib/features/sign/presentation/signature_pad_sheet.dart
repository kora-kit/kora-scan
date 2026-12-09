import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const double _padAspect = 2.5;

class SignaturePadSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<SavedSignature?> show(BuildContext context) =>
      BrickBottomSheet.show<SavedSignature>(
        context: context,
        title: AppLocalizations.of(context).signaturePadTitle,
        builder: (_) => const SignaturePadSheet(),
      );

  @override
  ConsumerState<SignaturePadSheet> createState() => _SignaturePadSheetState();
}

class _SignaturePadSheetState extends ConsumerState<SignaturePadSheet> {
  final _strokes = <InkStroke>[];
  String? _problem;
  bool _saving = false;

  void _start(PointerDownEvent event) => setState(() {
    _problem = null;
    _strokes.add([_sample(event)]);
  });

  void _extend(PointerMoveEvent event) =>
      setState(() => _strokes.last.add(_sample(event)));

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await ref
        .read(signatureLibraryProvider.notifier)
        .save(_strokes);
    if (!mounted) return;
    switch (saved) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        setState(() {
          _saving = false;
          _problem = AppLocalizations.of(context).signFailure(failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final problem = _problem;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.signaturePadHint, style: tokens.typography.caption),
        SizedBox(height: tokens.spacing.sm),
        Semantics(
          label: l10n.signaturePadLabel,
          child: AspectRatio(
            aspectRatio: _padAspect,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.colors.surfaceRaised,
                border: Border.all(color: tokens.colors.outline),
                borderRadius: tokens.radius.card,
              ),
              child: Listener(
                onPointerDown: _start,
                onPointerMove: _extend,
                child: CustomPaint(
                  painter: _InkPainter(
                    strokes: _strokes,
                    color: tokens.colors.onSurface,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        if (problem != null) ...[
          SizedBox(height: tokens.spacing.sm),
          BrickStatusBanner(
            message: problem,
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
        ],
        SizedBox(height: tokens.spacing.md),
        _PadActions(
          canSave: _strokes.isNotEmpty,
          saving: _saving,
          onClear: () => setState(_strokes.clear),
          onSave: _save,
        ),
      ],
    );
  }
}

InkSample _sample(PointerEvent event) {
  final range = event.pressureMax - event.pressureMin;
  final pressure = range > 0
      ? ((event.pressure - event.pressureMin) / range).clamp(0.0, 1.0)
      : 0.5;
  return (
    x: event.localPosition.dx,
    y: event.localPosition.dy,
    pressure: pressure,
  );
}

class _PadActions extends StatelessWidget {
  const new({
    required this.canSave,
    required this.saving,
    required this.onClear,
    required this.onSave,
  });

  final bool canSave;
  final bool saving;
  final VoidCallback onClear;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: BrickButton(
            label: l10n.signaturePadClear,
            variant: BrickButtonVariant.secondary,
            expand: true,
            onPressed: canSave && !saving ? onClear : null,
          ),
        ),
        SizedBox(width: context.brick.spacing.sm),
        Expanded(
          child: BrickButton(
            label: l10n.signaturePadSave,
            expand: true,
            loading: saving,
            onPressed: canSave ? onSave : null,
          ),
        ),
      ],
    );
  }
}

class _InkPainter extends CustomPainter {
  const new({required this.strokes, required this.color});

  final List<InkStroke> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      for (var i = 0; i < stroke.length; i++) {
        final from = stroke[i == 0 ? 0 : i - 1];
        final to = stroke[i];
        paint.strokeWidth = signatureStrokeWidth * (0.5 + to.pressure);
        canvas.drawLine(Offset(from.x, from.y), Offset(to.x, to.y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter oldDelegate) => true;
}
