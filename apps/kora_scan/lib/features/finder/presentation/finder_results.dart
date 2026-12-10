import 'package:kora_scan/features/finder/domain/found_photo.dart';
import 'package:kora_scan/features/finder/presentation/finder_tile.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FinderResults extends StatelessWidget {
  const new({
    required this.results,
    required this.selected,
    required this.onToggle,
    super.key,
  });

  final List<FoundPhoto> results;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final months = <DateTime, List<FoundPhoto>>{};
    for (final photo in results) {
      final taken = photo.takenAt.toLocal();
      months
          .putIfAbsent(DateTime(taken.year, taken.month), () => [])
          .add(photo);
    }
    final order = months.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final month in order) ...[
          KoraSectionHeader(title: l10n.finderMonth(month)),
          PrimaryScrollController.none(
            child: KoraTileGrid<FoundPhoto>(
              items: months[month] ?? const [],
              keyOf: (photo) => photo.id,
              labelOf: (photo) =>
                  l10n.finderPhotoLabel(photo.takenAt.toLocal()),
              tileBuilder: (context, photo) => FinderTile(photo: photo),
              selected: selected,
              selecting: true,
              onToggle: (photo) => onToggle(photo.id),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
            ),
          ),
        ],
      ],
    );
  }
}
