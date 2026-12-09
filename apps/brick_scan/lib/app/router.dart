import 'package:brick_scan/features/capture/presentation/capture_corner_screen.dart';
import 'package:brick_scan/features/capture/presentation/capture_pages_screen.dart';
import 'package:brick_scan/features/capture/presentation/capture_screen.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/combine/presentation/merge_screen.dart';
import 'package:brick_scan/features/combine/presentation/split_screen.dart';
import 'package:brick_scan/features/document_view/presentation/page_viewer_screen.dart';
import 'package:brick_scan/features/document_view/presentation/text_view_screen.dart';
import 'package:brick_scan/features/documents/presentation/corner_editor_screen.dart';
import 'package:brick_scan/features/documents/presentation/document_screen.dart';
import 'package:brick_scan/features/documents/presentation/facing_split_screen.dart';
import 'package:brick_scan/features/documents/presentation/folder_screen.dart';
import 'package:brick_scan/features/editing/presentation/look_editor_screen.dart';
import 'package:brick_scan/features/editing/presentation/page_grid_screen.dart';
import 'package:brick_scan/features/editing/presentation/review_studio_screen.dart';
import 'package:brick_scan/features/editing/presentation/save_scans_screen.dart';
import 'package:brick_scan/features/editing/presentation/trim_editor_screen.dart';
import 'package:brick_scan/features/erase/presentation/erase_screen.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_screen.dart';
import 'package:brick_scan/features/feedback/presentation/picture_mark_screen.dart';
import 'package:brick_scan/features/finder/presentation/finder_screen.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_all_screen.dart';
import 'package:brick_scan/features/flatten/presentation/flatten_screen.dart';
import 'package:brick_scan/features/library/presentation/library_screen.dart';
import 'package:brick_scan/features/library/presentation/privacy_screen.dart';
import 'package:brick_scan/features/markup/presentation/markup_screen.dart';
import 'package:brick_scan/features/redact/presentation/redact_screen.dart';
import 'package:brick_scan/features/settings/presentation/settings_screen.dart';
import 'package:brick_scan/features/sign/domain/signature_photo.dart';
import 'package:brick_scan/features/sign/presentation/sign_screen.dart';
import 'package:brick_scan/features/sign/presentation/signature_pad_screen.dart';
import 'package:brick_scan/features/sign/presentation/signature_photo_screen.dart';
import 'package:brick_scan/features/text/presentation/found_screen.dart';
import 'package:brick_scan/features/text/presentation/search_screen.dart';
import 'package:brick_scan/features/tools/presentation/tools_screen.dart';
import 'package:brick_scan/features/trash/presentation/trash_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const vault = '/';
  static const folder = '/folder';
  static const capture = '/capture';
  static const capturePages = '/capture/pages';
  static const captureCorners = '/capture/corners';
  static const captureItemParameter = 'item';
  static const captureFileParameter = 'file';
  static const recentlyDeleted = '/deleted';
  static const settings = '/settings';
  static const tools = '/tools';
  static const privacy = '/privacy';
  static const feedback = '/feedback';
  static const feedbackMark = '/feedback/mark';
  static const feedbackPictureParameter = 'picture';

  static String feedbackMarkLocation(String pictureId) => Uri(
    path: feedbackMark,
    queryParameters: {feedbackPictureParameter: pictureId},
  ).toString();

  static const search = '/search';
  static const finder = '/find';
  static const document = '/document/:$documentIdParameter';
  static const corners = '$document/page/:$pageIdParameter/corners';
  static const backCorners = '$document/page/:$pageIdParameter/back-corners';
  static const trim = '$document/page/:$pageIdParameter/trim';
  static const look = '$document/page/:$pageIdParameter/look';
  static const facingSplit = '$document/page/:$pageIdParameter/split';
  static const markup = '$document/page/:$pageIdParameter/markup';
  static const erase = '$document/page/:$pageIdParameter/erase';
  static const flatten = '$document/page/:$pageIdParameter/flatten';
  static const flattenAll = '$document/flatten';
  static const review = '$document/review';
  static const pages = '$document/pages';
  static const freshParameter = 'fresh';
  static const saveScans = '/scan/save';
  static const sign = '$document/sign';
  static const signaturePad = '/signature/draw';
  static const signaturePhoto = '/signature/photo';
  static const sourceParameter = 'from';
  static const redact = '$document/redact';
  static const found = '$document/found';
  static const merge = '/merge';
  static const split = '$document/split-pages';
  static const pagesParameter = 'pages';
  static const pageParameter = 'page';
  static const stampParameter = 'stamp';
  static const idsParameter = 'ids';
  static const pageView = '$document/view';
  static const documentText = '$document/text';
  static const findParameter = 'find';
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

  static const captureDocumentParameter = 'document';

  static String captureLocation(String? folderId, {String? documentId}) => Uri(
    path: capture,
    queryParameters: {
      folderIdParameter: ?folderId,
      captureDocumentParameter: ?documentId,
    },
  ).toString();

  static String capturePagesLocation(
    String? folderId, {
    required int item,
    String? documentId,
  }) => Uri(
    path: capturePages,
    queryParameters: {
      folderIdParameter: ?folderId,
      captureDocumentParameter: ?documentId,
      captureItemParameter: '$item',
    },
  ).toString();

  static String captureCornersLocation(
    String? folderId, {
    required String fileId,
    String? documentId,
  }) => Uri(
    path: captureCorners,
    queryParameters: {
      folderIdParameter: ?folderId,
      captureDocumentParameter: ?documentId,
      captureFileParameter: fileId,
    },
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

  static String pageViewLocation(
    String documentId, {
    String? pageId,
    String? find,
  }) => Uri(
    path: '${documentPath(documentId)}/view',
    queryParameters: {pageIdParameter: ?pageId, findParameter: ?find},
  ).toString();

  static String documentTextLocation(String documentId, {String? pageId}) =>
      Uri(
        path: '${documentPath(documentId)}/text',
        queryParameters: {pageIdParameter: ?pageId},
      ).toString();

  static String signPath(String documentId) =>
      '${documentPath(documentId)}/sign';

  static String stampsLocation(String documentId) => Uri(
    path: signPath(documentId),
    queryParameters: {stampParameter: '1'},
  ).toString();

  static String signaturePhotoLocation(String source) => Uri(
    path: signaturePhoto,
    queryParameters: {sourceParameter: source},
  ).toString();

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

  static String splitEachLocation(String documentId) => Uri(
    path: '${documentPath(documentId)}/split-pages',
    queryParameters: {pagesParameter: splitEveryPage},
  ).toString();

  static String redactPath(String documentId) =>
      '${documentPath(documentId)}/redact';

  static String cornersPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/corners';

  static String trimPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/trim';

  static String lookPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/look';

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

  static String reviewLocation(
    String documentId, {
    String? pageId,
    bool fresh = false,
  }) => Uri(
    path: '${documentPath(documentId)}/review',
    queryParameters: {pageIdParameter: ?pageId, if (fresh) freshParameter: '1'},
  ).toString();

  static String saveScansLocation(List<String> documentIds) => Uri(
    path: saveScans,
    queryParameters: {idsParameter: documentIds.join(',')},
  ).toString();

  static String pagesPath(String documentId) =>
      '${documentPath(documentId)}/pages';

  static String facingSplitPath(String documentId, String pageId) =>
      '${documentPath(documentId)}/page/$pageId/split';
}

final List<GoRoute> captureDetailRoutes = [
  GoRoute(
    path: AppRoutes.capturePages,
    builder: (context, state) => CapturePagesScreen(
      folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
      documentId: state.uri.queryParameters[AppRoutes.captureDocumentParameter],
      initialItem:
          int.tryParse(
            state.uri.queryParameters[AppRoutes.captureItemParameter] ?? '',
          ) ??
          0,
    ),
  ),
  GoRoute(
    path: AppRoutes.captureCorners,
    builder: (context, state) => CaptureCornerScreen(
      folderId: state.uri.queryParameters[AppRoutes.folderIdParameter],
      documentId: state.uri.queryParameters[AppRoutes.captureDocumentParameter],
      fileId: state.uri.queryParameters[AppRoutes.captureFileParameter] ?? '',
    ),
  ),
];

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.vault,
      builder: (context, state) => const LibraryScreen(),
    ),
    GoRoute(
      path: AppRoutes.privacy,
      builder: (context, state) => const PrivacyScreen(),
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
    ...feedbackRoutes,
    GoRoute(
      path: AppRoutes.tools,
      builder: (context, state) => const ToolsScreen(),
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
        documentId:
            state.uri.queryParameters[AppRoutes.captureDocumentParameter],
      ),
    ),
    ...captureDetailRoutes,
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
    ...signatureRoutes,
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
      path: AppRoutes.pageView,
      builder: (context, state) => PageViewerScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.uri.queryParameters[AppRoutes.pageIdParameter],
        find: state.uri.queryParameters[AppRoutes.findParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.documentText,
      builder: (context, state) => TextViewScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.uri.queryParameters[AppRoutes.pageIdParameter],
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
        documentId: state.pathParameters[AppRoutes.documentIdParameter],
      ),
    ),
    GoRoute(
      path: AppRoutes.flattenAll,
      builder: (context, state) => FlattenAllScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.review,
      builder: (context, state) => ReviewStudioScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.uri.queryParameters[AppRoutes.pageIdParameter],
        fresh: state.uri.queryParameters.containsKey(AppRoutes.freshParameter),
      ),
    ),
    GoRoute(
      path: AppRoutes.saveScans,
      builder: (context, state) => SaveScansScreen(
        documentIds: state.uri.queryParameters[AppRoutes.idsParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.pages,
      builder: (context, state) => PageGridScreen(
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
      path: AppRoutes.trim,
      builder: (context, state) => TrimEditorScreen(
        documentId: state.pathParameters[AppRoutes.documentIdParameter] ?? '',
        pageId: state.pathParameters[AppRoutes.pageIdParameter] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.look,
      builder: (context, state) => LookEditorScreen(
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

final signatureRoutes = [
  GoRoute(
    path: AppRoutes.signaturePad,
    builder: (context, state) => const SignaturePadScreen(),
  ),
  GoRoute(
    path: AppRoutes.signaturePhoto,
    builder: (context, state) => SignaturePhotoScreen(
      source:
          state.uri.queryParameters[AppRoutes.sourceParameter] ==
              PhotoSource.camera.name
          ? PhotoSource.camera
          : PhotoSource.image,
    ),
  ),
];

final feedbackRoutes = [
  GoRoute(
    path: AppRoutes.feedback,
    builder: (context, state) => const FeedbackScreen(),
  ),
  GoRoute(
    path: AppRoutes.feedbackMark,
    builder: (context, state) => PictureMarkScreen(
      pictureId:
          state.uri.queryParameters[AppRoutes.feedbackPictureParameter] ?? '',
    ),
  ),
];
