import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/text/domain/contact_card.dart';
import 'package:brick_scan/features/text/domain/text_failure.dart';
import 'package:brick_scan/features/text/presentation/contact_controller.dart';
import 'package:brick_scan/features/text/presentation/text_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ContactSheet extends ConsumerWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).contactTitle,
        builder: (_) => ContactSheet(document: document),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(contactControllerProvider(document.id))) {
      AsyncData(value: Ok(:final value)) => _ContactForm(
        document: document,
        proposal: value,
      ),
      AsyncData(value: Err(:final failure)) => BrickStatusBanner(
        message: l10n.textFailure(failure),
        tone: BrickTone.warning,
        icon: Icons.warning_amber_outlined,
      ),
      AsyncError() => BrickStatusBanner(
        message: l10n.textFailure(const TextUnexpected('app.unexpected')),
        tone: BrickTone.danger,
        icon: Icons.error_outline,
      ),
      AsyncLoading() => BrickProgress(label: l10n.contactReading),
    };
  }
}

class _ContactForm extends ConsumerStatefulWidget {
  const new({required this.document, required this.proposal});

  final ScanDocument document;
  final ContactCard proposal;

  @override
  ConsumerState<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<_ContactForm> {
  static const _separator = ', ';

  late final _name = TextEditingController(text: widget.proposal.name);
  late final _organisation = TextEditingController(
    text: widget.proposal.organisation,
  );
  late final _jobTitle = TextEditingController(text: widget.proposal.jobTitle);
  late final _phones = TextEditingController(
    text: widget.proposal.phones.join(_separator),
  );
  late final _emails = TextEditingController(
    text: widget.proposal.emails.join(_separator),
  );
  late final _web = TextEditingController(text: widget.proposal.web);
  late final _address = TextEditingController(text: widget.proposal.address);
  TextFailure? _failure;
  bool _sharing = false;

  List<TextEditingController> get _all => [
    _name,
    _organisation,
    _jobTitle,
    _phones,
    _emails,
    _web,
    _address,
  ];

  @override
  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> _entries(TextEditingController controller) => [
    for (final entry in controller.text.split(_separator.trim()))
      if (entry.trim().isNotEmpty) entry.trim(),
  ];

  Future<void> _share() async {
    setState(() => _sharing = true);
    final failure = await ref
        .read(contactControllerProvider(widget.document.id).notifier)
        .share(
          ContactCard(
            name: _name.text.trim(),
            organisation: _organisation.text.trim(),
            jobTitle: _jobTitle.text.trim(),
            phones: _entries(_phones),
            emails: _entries(_emails),
            web: _web.text.trim(),
            address: _address.text.trim(),
          ),
          widget.document.title,
        );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _failure = failure;
      _sharing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final failure = _failure;
    final fields = [
      (l10n.contactName, _name, TextInputType.name),
      (l10n.contactOrganisation, _organisation, TextInputType.text),
      (l10n.contactJobTitle, _jobTitle, TextInputType.text),
      (l10n.contactPhones, _phones, TextInputType.phone),
      (l10n.contactEmails, _emails, TextInputType.emailAddress),
      (l10n.contactWeb, _web, TextInputType.url),
      (l10n.contactAddress, _address, TextInputType.streetAddress),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: l10n.textFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
          SizedBox(height: spacing.md),
        ],
        for (final (label, controller, keyboard) in fields) ...[
          BrickInput(
            label: label,
            controller: controller,
            keyboardType: keyboard,
          ),
          SizedBox(height: spacing.sm),
        ],
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.contactShare,
          icon: Icons.person_add_alt_1_outlined,
          loading: _sharing,
          expand: true,
          onPressed: _share,
        ),
      ],
    );
  }
}
