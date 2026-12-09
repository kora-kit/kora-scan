import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/screen_posture.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/features/sign/presentation/signature_pad_controls.dart';
import 'package:brick_scan/features/sign/presentation/signature_pad_surface.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignaturePadScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignaturePadScreen> createState() => _SignaturePadScreenState();
}

class _SignaturePadScreenState extends ConsumerState<SignaturePadScreen> {
  final _strokes = <InkStroke>[];
  late final ScreenPosture _posture;
  PenWeight _weight = PenWeight.medium;
  InkColour _ink = InkColour.black;
  int? _pointer;
  String? _problem;
  bool _saving = false;

  InkStyle get _style => InkStyle(strokeWidth: _weight.width, ink: _ink);

  @override
  void initState() {
    super.initState();
    _posture = ref.read(screenPostureProvider);
    unawaited(_posture.lieDown());
  }

  @override
  void dispose() {
    unawaited(_posture.standUp());
    super.dispose();
  }

  void _start(PointerDownEvent event) {
    if (_pointer != null || _saving) return;
    setState(() {
      _pointer = event.pointer;
      _problem = null;
      _strokes.add([_sample(event)]);
    });
  }

  void _extend(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    setState(() => _strokes.last.add(_sample(event)));
  }

  void _end(PointerEvent event) {
    if (event.pointer == _pointer) _pointer = null;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await ref
        .read(signatureLibraryProvider.notifier)
        .save(_strokes, style: _style);
    _settle(switch (saved) {
      Ok(:final value) => Ok(PickedSaved(value)),
      Err(:final failure) => Err(failure),
    });
  }

  Future<void> _useOnce() async {
    setState(() => _saving = true);
    final drawn = await ref.read(signRepositoryProvider).preview([
      for (final stroke in _strokes) List.of(stroke),
    ], style: _style);
    _settle(switch (drawn) {
      Ok(:final value) => Ok(PickedDrawn(value)),
      Err(:final failure) => Err(failure),
    });
  }

  void _settle(Result<PickedSignature, SignFailure> result) {
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        context.pop<PickedSignature>(value);
      case Err(:final failure):
        setState(() {
          _saving = false;
          _problem = AppLocalizations.of(context).signFailure(failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final problem = _problem;
    return BrickScaffold(
      padded: false,
      immersive: true,
      body: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (problem != null) ...[
              BrickStatusBanner(message: problem, tone: BrickTone.danger),
              SizedBox(height: spacing.xs),
            ],
            Expanded(
              child: SignaturePadSurface(
                strokes: _strokes,
                weight: _weight,
                ink: _ink,
                onStart: _start,
                onExtend: _extend,
                onEnd: _end,
              ),
            ),
            SizedBox(height: spacing.xs),
            SignaturePadControls(
              empty: _strokes.isEmpty,
              saving: _saving,
              weight: _weight,
              ink: _ink,
              onCancel: () => context.pop(),
              onClear: () => setState(_strokes.clear),
              onUndo: () => setState(_strokes.removeLast),
              onWeight: (weight) => setState(() => _weight = weight),
              onInk: (ink) => setState(() => _ink = ink),
              onUseOnce: _useOnce,
              onSave: _save,
            ),
          ],
        ),
      ),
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
