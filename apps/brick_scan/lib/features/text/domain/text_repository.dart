import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/page_line.dart';
import 'package:brick_scan/features/text/domain/search_hit.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/domain/text_summary.dart';

typedef TextProgress = ({int done, int total});

abstract interface class TextRepository {
  Future<int> newTicket();

  Stream<TextProgress> watch(int ticket);

  Future<void> cancel(int ticket);

  Future<Result<TextSummary, TextFailure>> recognise({
    required int ticket,
    required String documentId,
    required bool stoppedToo,
  });

  Future<Result<TextSummary, TextFailure>> recogniseAgain({
    required int ticket,
    required String documentId,
    required List<String> languages,
  });

  Future<Result<List<PageLine>, TextFailure>> pageText(String pageId);

  Future<Result<void, TextFailure>> stop(String documentId);

  Future<Result<void, TextFailure>> retryPage(String pageId);

  Future<Result<TextSummary, TextFailure>> status(String documentId);

  Future<Result<List<String>, TextFailure>> pending();

  Future<Result<List<SearchHit>, TextFailure>> search(
    String query, {
    String? folderId,
  });

  Future<Result<List<FoundLine>, TextFailure>> find(
    String documentId,
    String query,
  );

  Future<Result<TitleIdeas, TextFailure>> suggestTitles(String documentId);

  Future<Result<ContactCard, TextFailure>> proposeContact(String documentId);

  Future<Result<void, TextFailure>> writeContact(
    ContactCard contact,
    String destination,
  );
}
