import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/library/domain/folder_name.dart';
import 'package:brick_scan/features/library/domain/library_entries.dart';
import 'package:brick_scan/features/library/domain/library_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'library_harness.dart';

ScanDocument _doc(
  String id,
  String title,
  DateTime changed,
  DateTime created,
) => ScanDocument(
  id: id,
  folderId: null,
  title: title,
  pageCount: 1,
  changedAt: changed,
  createdAt: created,
);

final _march = DateTime(2026, 3, 10);
final _april = DateTime(2026, 4, 2);
final _may = DateTime(2026, 5, 20);

List<String> _titles(List<ScanDocument> documents) => [
  for (final d in documents) d.title,
];

void main() {
  final documents = [
    _doc('1', 'éclair', _march, _march),
    _doc('2', 'Zebra', _may, _march),
    _doc('3', 'apple', _april, _may),
  ];

  test('date changed, newest first, is the default order', () {
    expect(_titles(orderDocuments(documents, const LibraryView())), [
      'Zebra',
      'apple',
      'éclair',
    ]);
  });

  test('title order ignores case and accents and reverses', () {
    const az = LibraryView(order: LibraryOrder.title, ascending: true);
    expect(_titles(orderDocuments(documents, az)), [
      'apple',
      'éclair',
      'Zebra',
    ]);
    expect(_titles(orderDocuments(documents, az.copyWith(ascending: false))), [
      'Zebra',
      'éclair',
      'apple',
    ]);
  });

  test('equal titles fall back to the newest created first', () {
    final twins = [
      _doc('a', 'Bill', _march, _march),
      _doc('b', 'bill', _march, _may),
    ];
    const az = LibraryView(order: LibraryOrder.title, ascending: true);
    expect([for (final d in orderDocuments(twins, az)) d.id], ['b', 'a']);
  });

  test('ordering by date groups documents under one header per month', () {
    final entries = arrangeDocuments(documents, const LibraryView());
    expect(entries.whereType<MonthEntry>().length, 3);
    expect(entries.first, isA<MonthEntry>());
    const byTitle = LibraryView(order: LibraryOrder.title);
    expect(
      arrangeDocuments(documents, byTitle).whereType<MonthEntry>(),
      isEmpty,
    );
    const off = LibraryView(monthHeaders: false);
    expect(arrangeDocuments(documents, off).whereType<MonthEntry>(), isEmpty);
  });

  test('pinned documents lead, newest pin first, above month headers', () {
    final pinned = [
      ...documents,
      _doc('4', 'Old pin', _march, _march).copyWith(pinnedAt: _april),
      _doc('5', 'New pin', _march, _march).copyWith(pinnedAt: _may),
    ];
    final entries = arrangeDocuments(pinned, const LibraryView());
    expect(entries.first, isA<PinnedEntry>());
    final titles = [
      for (final e in entries.take(3))
        if (e is DocumentEntry) e.document.title,
    ];
    expect(titles, ['New pin', 'Old pin']);
    expect(entries[3], isA<MonthEntry>());
    expect(
      entries.whereType<DocumentEntry>().where(
        (e) => e.document.title.endsWith('pin'),
      ),
      hasLength(2),
    );
  });

  test('a folder name is trimmed, bounded and unique ignoring case', () {
    final folders = [folder(taxesId, 'Taxes')];
    expect(folderNameProblem('  ', folders), FolderNameProblem.empty);
    expect(folderNameProblem('x' * 81, folders), FolderNameProblem.tooLong);
    expect(folderNameProblem(' TAXES ', folders), FolderNameProblem.taken);
    expect(folderNameProblem('Taxes', folders, exceptId: taxesId), isNull);
    expect(folderNameProblem('Receipts', folders), isNull);
  });
}
