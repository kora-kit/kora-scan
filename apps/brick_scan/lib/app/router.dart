import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/combine/presentation/merge_screen.dart';
import 'package:brick_scan/features/combine/presentation/split_screen.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/document_screen.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:brick_scan/features/documents/presentation/folder_screen.dart';
import 'package:brick_scan/features/erase/presentation/erase_screen.dart';
import 'package:brick_scan/features/finder/presentation/finder_screen.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_all_screen.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_screen.dart';
import 'package:brick_scan/features/markup/presentation/markup_screen.dart';
import 'package:brick_scan/features/redact/presentation/redact_screen.dart';
import 'package:brick_scan/features/settings/presentation/settings_screen.dart';
import 'package:brick_scan/features/sign/presentation/sign_screen.dart';
import 'package:brick_scan/features/text/presentation/found_screen.dart';
import 'package:brick_scan/features/text/presentation/search_screen.dart';
import 'package:brick_scan/features/trash/presentation/trash_screen.dart';
import 'package:brick_scan/features/vault/presentation/vault_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const vault = '/';
  static const folder = '/folder';
  static const capture = '/capture';
  static const recentlyDeleted = '/deleted';
  static const settings = '/settings';
  static const search = '/search';
  static const finder = '/find';
  static const document = '/document/:$documentIdParameter';
  static const corners = '$document/page/:$pageIdParameter/corners';
  static const backCorners = '$document/page/:$pageIdParameter/back-corners';
  static const facingSplit = '$document/page/:$pageIdParameter/split';
  static const markup = '$document/page/:$pageIdParameter/markup';
  static const erase = '$document/page/:$pageIdParameter/erase';
  static const flatten = '$document/page/:$pageIdParameter/flatten';
  static const flattenAll = '$document/flatten';
  static const sign = '$document/sign';
  static const redact = '$document/redact';
  static const found = '$document/found';
  static const merge = '/merge';
  static const split = '$document/split-pages';
  static const pagesParameter = 'pages';
  static const pageParameter = 'page';
  static const stampParameter = 'stamp';
  static const idsParameter = 'ids';
  static const queryParameter = 'q';
  static const documentIdParameter = 'id';
  static const pageIdParameter = 'page';
  static const folderIdParameter = 'id';
  static const folderNameParameter = 'name';

  static String folderLocation({required String? id, required String name}) =>
      Uri(
        path: folder,
        queryParameters: {folderNameParameter: name, folderIdParameter: ?id},
      ).toString();

  static String captureLocation(String? folderId) => Uri(
    path: capture,
    queryParameters: {folderIdParameter: ?folderId},
  ).toString();

  static String searchLocation(String? folderId) => Uri(
    path: search,
    queryParameters: {folderIdParameter: ?folderId},
  ).toString();

  static String finderLocation(String? folderId) => Uri(
    path: finder,
    queryParameters: {folderIdParameter: ?folderId},
  ).toString();

  static String documentPath(String id) => '/document/$id';

  static String foundLocation(String documentId, String query) => Uri(
    path: '${documentPath(documentId)}/found',
    queryParameters: {queryParameter: query},
  ).toString();

  static String signPath(String documentId) =>
      '${documentPath(documentId)}/sign';

  static String mergeLocation(List<String> documentIds) => Uri(
    path: merge,
    queryParameters: {idsParameter: documentIds.join(',')},
  ).toString();

  static String splitLocation(
    String documentId, {
    List<int> pageNumbers = const [],
  }) => Uri(
    path: '${documentPath(documentId)}/split-pages',
    queryParameters: pageNumbers.isEmpty
        ? null
        : {pagesParameter: pageNumbers.join(',')},
  ).toString();

  static String redactPath(String documentId) =>
      '${documentPath(documentId)}/redact';

  static String cornersPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/corners';

  static String backCornersPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/back-corners';

  static String flattenPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/flatten';

  static String flattenAllPath(String documentId) =>
      '${documentPath(documentId)}/flatten';

  static String erasePath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/erase';

  static String markupPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/markup';

  static String facingSplitPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/split';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.vault,
      builder: (context, state) => const VaultScreen(),
    ),
    GoRoute(
      path: AppRoutes.folder,
      builder: (context, state) => FolderScreen(
        folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
        title: state.uri.queryParameters[AppRoutes.folderNameParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => SearchScreen(
        folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.finder,
      builder: (context, state) => FinderScreen(
        folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.recentlyDeleted,
      builder: (context, state) => const TrashScreen(),
    ),
    GoRoute(
      path: AppRoutes.capture,
      builder: (context, state) => CaptureScreen(
        folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.document,
      builder: (context, state) => DocumentScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.sign,
      builder: (context, state) => SignScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        startPage: state.uri.queryParameters[AppRoutes.pageParameter],
        stamp: state.uri.queryParameters.containsKey(AppRoutes.stampParameter),
      ),
    ),
    GoRoute(
      path: AppRoutes.merge,
      builder: (context, state) => MergeScreen(
        seed: state.uri.queryParameters[AppRoutes.idsParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.split,
      builder: (context, state) => SplitScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        picked: state.uri.queryParameters[AppRoutes.pagesParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.found,
      builder: (context, state) => FoundScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        query: state.uri.queryParameters[AppRoutes.queryParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.redact,
      builder: (context, state) => RedactScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        startPage: state.uri.queryParameters[AppRoutes.pageParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.flatten,
      builder: (context, state) => FlattenScreen(
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.flattenAll,
      builder: (context, state) => FlattenAllScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.erase,
      builder: (context, state) => EraseScreen(
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.markup,
      builder: (context, state) => MarkupScreen(
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.facingSplit,
      builder: (context, state) => FacingSplitScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.corners,
      builder: (context, state) => CornerEditorScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.backCorners,
      builder: (context, state) => CornerEditorScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
        back: true,
      ),
    ),
  ],
);
