import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showSortSheet(BuildContext context) => BrickBottomSheet.show<void>(
  context: context,
  title: AppLocalizations.of(context).librarySortTitle,
  grouped: true,
  closeLabel: AppLocalizations.of(context).libraryCancel,
  builder: (_) => const _SortSheet(),
);

extension LibraryOrderText on AppLocalizations {
  String libraryOrderName(LibraryOrder order) => switch (order) {
    LibraryOrder.changed => libraryOrderChanged,
    LibraryOrder.created => libraryOrderCreated,
    LibraryOrder.title => libraryOrderTitle,
  };

  String libraryDirectionName(LibraryView view) =>
      switch ((view.order, view.ascending)) {
        (LibraryOrder.title, true) => libraryAToZ,
        (LibraryOrder.title, false) => libraryZToA,
        (_, true) => libraryOldestFirst,
        (_, false) => libraryNewestFirst,
      };
}

class _SortSheet extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(libraryViewControllerProvider).value;
    if (view == null) return const SizedBox.shrink();
    final controller = ref.read(libraryViewControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickRadioGroup<LibraryOrder>(
          header: l10n.libraryOrderGroup,
          value: view.order,
          onChanged: controller.order,
          options: [
            for (final order in LibraryOrder.values)
              BrickRadioOption(
                value: order,
                title: l10n.libraryOrderName(order),
              ),
          ],
        ),
        BrickListSection(
          children: [
            BrickListItem(
              title: l10n.libraryDirectionName(view),
              icon: Icons.swap_vert_rounded,
              hue: BrickHue.accent,
              showChevron: false,
              onTap: controller.reverse,
            ),
          ],
        ),
        BrickRadioGroup<LibraryLayout>(
          header: l10n.libraryViewGroup,
          value: view.layout,
          onChanged: controller.layout,
          options: [
            BrickRadioOption(
              value: LibraryLayout.list,
              title: l10n.libraryList,
              icon: Icons.view_agenda_outlined,
            ),
            BrickRadioOption(
              value: LibraryLayout.grid,
              title: l10n.libraryGrid,
              icon: Icons.grid_view_rounded,
            ),
          ],
        ),
        if (view.order != LibraryOrder.title)
          BrickListSection(
            children: [
              BrickSwitchItem(
                title: l10n.libraryMonthHeaders,
                icon: Icons.calendar_month_outlined,
                value: view.monthHeaders,
                onChanged: (on) => controller.monthHeaders(on: on),
              ),
            ],
          ),
      ],
    );
  }
}
