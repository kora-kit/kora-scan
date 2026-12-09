import 'package:brick_scan/features/capture/domain/captured_page.dart';
import 'package:brick_scan/features/capture/domain/page_straightening.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/capture_flight_picture.dart';
import 'package:brick_scan/features/capture/presentation/viewfinder/preview_fit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef FlightAnchors = ({
  Key stage,
  Key tray,
  int arrivingPages,
  int arrivingItems,
});

typedef _Flight = ({
  int serial,
  CapturedPage page,
  String? documentId,
  int pages,
  int items,
  bool travels,
  Rect? from,
  Rect? to,
});

class CaptureFlights extends ConsumerStatefulWidget {
  const new({
    required this.target,
    required this.aspectRatio,
    required this.builder,
    super.key,
  });

  final CaptureTarget target;
  final double? Function() aspectRatio;
  final Widget Function(BuildContext context, FlightAnchors anchors) builder;

  @override
  ConsumerState<CaptureFlights> createState() => _CaptureFlightsState();
}

class _CaptureFlightsState extends ConsumerState<CaptureFlights> {
  final GlobalKey _layer = GlobalKey();
  final GlobalKey _stage = GlobalKey();
  final GlobalKey _tray = GlobalKey();
  final _flights = <_Flight>[];
  int _flashes = 0;
  Rect? _flashOver;

  Rect? _rectOf(GlobalKey key) {
    final layer = _layer.currentContext?.findRenderObject();
    final box = key.currentContext?.findRenderObject();
    if (layer is! RenderBox || box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: layer) & box.size;
  }

  Rect? _pageIn(Rect stage, CapturedPage page) {
    final fractions = page.detectedFractions;
    if (fractions == null) return stage;
    final picture = coverRect(
      stage.size,
      widget.aspectRatio(),
    ).shift(stage.topLeft);
    final bounds = boundsOf(fractions);
    final seen = Rect.fromLTRB(
      picture.left + bounds.left * picture.width,
      picture.top + bounds.top * picture.height,
      picture.left + bounds.right * picture.width,
      picture.top + bounds.bottom * picture.height,
    ).intersect(stage);
    return seen.width > 0 && seen.height > 0 ? seen : stage;
  }

  void _changed(CaptureState? before, CaptureState now) {
    final animated = !MediaQuery.disableAnimationsOf(context);
    if (animated && now.shutters != (before?.shutters ?? 0)) {
      setState(() {
        _flashes = now.shutters;
        _flashOver = _rectOf(_stage);
      });
    }
    final shot = now.shot;
    if (shot == null || shot == before?.shot) return;
    setState(
      () => _flights.add((
        serial: shot.serial,
        page: shot.page,
        documentId: shot.documentId,
        pages: (now.pageCount - (before?.pageCount ?? 0)).clamp(0, 2),
        items: (now.items.length - (before?.items.length ?? 0)).clamp(0, 1),
        travels: animated,
        from: null,
        to: null,
      )),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _place(shot.serial));
  }

  void _place(int serial) {
    if (!mounted) return;
    final index = _flights.indexWhere((flight) => flight.serial == serial);
    if (index < 0) return;
    final stage = _rectOf(_stage);
    final tray = _rectOf(_tray);
    if (stage == null || tray == null) {
      setState(() => _flights.removeAt(index));
      return;
    }
    final flight = _flights[index];
    setState(
      () => _flights[index] = (
        serial: flight.serial,
        page: flight.page,
        documentId: flight.documentId,
        pages: flight.pages,
        items: flight.items,
        travels: flight.travels,
        from: _pageIn(stage, flight.page),
        to: tray,
      ),
    );
  }

  void _landed(int serial) =>
      setState(() => _flights.removeWhere((flight) => flight.serial == serial));

  @override
  Widget build(BuildContext context) {
    ref.listen(captureControllerProvider(widget.target), _changed);
    final stage = _flashOver;
    return Stack(
      key: _layer,
      fit: StackFit.expand,
      children: [
        widget.builder(context, (
          stage: _stage,
          tray: _tray,
          arrivingPages: _flights.fold(0, (sum, flight) => sum + flight.pages),
          arrivingItems: _flights.fold(0, (sum, flight) => sum + flight.items),
        )),
        IgnorePointer(
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (stage != null)
                  ShutterFlash(key: ValueKey((flash: _flashes)), over: stage),
                for (final flight in _flights)
                  if ((flight.from, flight.to) case (final from?, final to?))
                    CaptureFlightPicture(
                      key: ValueKey((flight: flight.serial)),
                      page: flight.page,
                      documentId: flight.documentId,
                      from: from,
                      to: to,
                      travels: flight.travels,
                      onLanded: () => _landed(flight.serial),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
