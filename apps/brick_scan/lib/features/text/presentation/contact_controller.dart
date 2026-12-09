import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/export/domain/export_file_name.dart';
import 'package:brick_scan/features/text/data/text_providers.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'contact_controller.g.dart';

const contactMimeType = 'text/vcard';
const _contactExtension = 'vcf';

@riverpod
class ContactController extends _$ContactController {
  @override
  Future<Result<ContactCard, TextFailure>> build(String documentId) =>
      ref.watch(textRepositoryProvider).proposeContact(documentId);

  Future<TextFailure?> share(ContactCard contact, String fallbackName) async {
    final target = ref.read(exportTargetProvider);
    final folder = await target.reserveFolder();
    try {
      final name = contact.name.isEmpty ? fallbackName : contact.name;
      final path = '$folder/${exportFileName(name, _contactExtension)}';
      final written = await ref
          .read(textRepositoryProvider)
          .writeContact(contact, path);
      if (written case Err(:final failure)) return failure;
      await target.share([path], mimeType: contactMimeType);
      return null;
    } finally {
      await target.release(folder);
    }
  }
}
