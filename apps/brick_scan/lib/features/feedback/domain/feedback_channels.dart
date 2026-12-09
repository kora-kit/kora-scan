import 'package:flutter/foundation.dart';

const feedbackRepositoryUrl = '';
const feedbackContactAddress = '';

@immutable
class FeedbackChannels {
  const new({
    this.repositoryUrl = feedbackRepositoryUrl,
    this.contactAddress = feedbackContactAddress,
  });

  final String repositoryUrl;
  final String contactAddress;

  Uri? get _repository {
    final address = repositoryUrl.trim();
    if (address.isEmpty) return null;
    final uri = Uri.tryParse(address);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) return null;
    return uri;
  }

  bool get takesIssues => _repository != null;

  Uri? issuePage({required String label, required String title}) {
    final repository = _repository;
    if (repository == null) return null;
    return Uri(
      scheme: repository.scheme,
      host: repository.host,
      port: repository.hasPort ? repository.port : null,
      pathSegments: [
        ...repository.pathSegments.where((segment) => segment.isNotEmpty),
        'issues',
        'new',
      ],
      queryParameters: {'title': title, 'labels': label},
    );
  }
}
