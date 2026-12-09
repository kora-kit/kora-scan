import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

const double _step = 0.1;
const double _mostTrimmed = 0.8;
const double _gripShare = 0.25;

enum _Edge { left, top, right, bottom }

class SignatureCropFrame extends StatefulWidget {
  const new({required this.lifted, required this.onTrim, super.key});

  final LiftedSignature lifted;
  final ValueChanged<InkRegion>? onTrim;

  @override
  State<SignatureCropFrame> createState() => _SignatureCropFrameState();
}

class _SignatureCropFrameState extends State<SignatureCropFrame> {
  Map<_Edge, double> _trim = {for (final edge in _Edge.values) edge: 0.0};

  @override
  void didUpdateWidget(SignatureCropFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.lifted, widget.lifted)) {
      _trim = {for (final edge in _Edge.values) edge: 0.0};
    }
  }

  double _of(_Edge edge) => _trim[edge] ?? 0;

  double _across(_Edge edge) => switch (edge) {
    _Edge.left => _of(_Edge.right),
    _Edge.right => _of(_Edge.left),
    _Edge.top => _of(_Edge.bottom),
    _Edge.bottom => _of(_Edge.top),
  };

  void _move(_Edge edge, double by) => setState(() {
    final most = (_mostTrimmed - _across(edge)).clamp(0.0, _mostTrimmed);
    _trim = {..._trim, edge: (_of(edge) + by).clamp(0.0, most)};
  });

  void _commit() {
    if (_trim.values.every((trim) => trim == 0)) return;
    widget.onTrim?.call(
      widget.lifted.region.trimmed(
        left: _of(_Edge.left),
        top: _of(_Edge.top),
        right: _of(_Edge.right),
        bottom: _of(_Edge.bottom),
      ),
    );
  }

  void _nudge(_Edge edge) {
    _move(edge, _step);
    _commit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lifted = widget.lifted;
    final enabled = widget.onTrim != null;
    final margin = context.brick.spacing.minTapTarget / 2;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(margin),
            child: AspectRatio(
              aspectRatio: lifted.width / lifted.height,
              child: Image.memory(
                lifted.ink,
                fit: BoxFit.fill,
                gaplessPlayback: true,
                semanticLabel: l10n.signaturePhotoPreview,
              ),
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = EdgeInsets.all(margin).deflateSize(box.biggest);
                return Stack(
                  children: [
                    for (final edge in _Edge.values)
                      _Grip(
                        edge: edge,
                        trim: _of(edge),
                        size: size,
                        onDrag: enabled
                            ? (pixels) => _move(edge, pixels / edge.span(size))
                            : null,
                        onDrop: _commit,
                        onNudge: enabled ? () => _nudge(edge) : null,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

extension on _Edge {
  bool get upright => this == _Edge.left || this == _Edge.right;

  double span(Size size) => upright ? size.width : size.height;

  String label(AppLocalizations l10n) => switch (this) {
    _Edge.left => l10n.signaturePhotoCropLeft,
    _Edge.top => l10n.signaturePhotoCropTop,
    _Edge.right => l10n.signaturePhotoCropRight,
    _Edge.bottom => l10n.signaturePhotoCropBottom,
  };
}

class _Grip extends StatelessWidget {
  const new({
    required this.edge,
    required this.trim,
    required this.size,
    required this.onDrag,
    required this.onDrop,
    required this.onNudge,
  });

  final _Edge edge;
  final double trim;
  final Size size;
  final ValueChanged<double>? onDrag;
  final VoidCallback onDrop;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final reach = tokens.spacing.minTapTarget;
    final cut = trim * edge.span(size);
    final inward = edge == _Edge.left || edge == _Edge.top ? 1.0 : -1.0;
    final drag = onDrag;
    void dragged(DragUpdateDetails details) =>
        drag?.call((details.primaryDelta ?? 0) * inward);
    return Positioned(
      left: edge == _Edge.right ? null : (edge.upright ? 0 : reach / 2),
      right: edge == _Edge.left ? null : (edge.upright ? 0 : reach / 2),
      top: edge == _Edge.bottom ? null : (edge.upright ? reach / 2 : 0),
      bottom: edge == _Edge.top ? null : (edge.upright ? reach / 2 : 0),
      width: edge.upright ? cut + reach : null,
      height: edge.upright ? null : cut + reach,
      child: Semantics(
        button: true,
        enabled: onNudge != null,
        label: edge.label(AppLocalizations.of(context)),
        onTap: onNudge,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: onNudge,
          onHorizontalDragUpdate: edge.upright && drag != null ? dragged : null,
          onHorizontalDragEnd: edge.upright ? (_) => onDrop() : null,
          onVerticalDragUpdate: !edge.upright && drag != null ? dragged : null,
          onVerticalDragEnd: edge.upright ? null : (_) => onDrop(),
          child: Align(
            alignment: switch (edge) {
              _Edge.left => Alignment.centerLeft,
              _Edge.right => Alignment.centerRight,
              _Edge.top => Alignment.topCenter,
              _Edge.bottom => Alignment.bottomCenter,
            },
            child: _GripBar(
              edge: edge,
              cut: cut,
              length: edge.upright ? size.height : size.width,
            ),
          ),
        ),
      ),
    );
  }
}

class _GripBar extends StatelessWidget {
  const new({required this.edge, required this.cut, required this.length});

  final _Edge edge;
  final double cut;
  final double length;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final thick = tokens.spacing.xs;
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.primary,
        borderRadius: tokens.radius.pill,
      ),
      child: SizedBox(
        width: edge.upright ? thick : length * _gripShare,
        height: edge.upright ? length * _gripShare : thick,
      ),
    );
    final shade = ColoredBox(
      color: tokens.colors.scrim,
      child: SizedBox(
        width: edge.upright ? cut : length,
        height: edge.upright ? length : cut,
      ),
    );
    final margin = SizedBox.square(dimension: tokens.spacing.minTapTarget / 2);
    final parts = edge == _Edge.left || edge == _Edge.top
        ? [margin, shade, bar]
        : [bar, shade, margin];
    return edge.upright
        ? Row(mainAxisSize: MainAxisSize.min, children: parts)
        : Column(mainAxisSize: MainAxisSize.min, children: parts);
  }
}
