import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_controller.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_quote.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_section.dart';
import 'package:kora_scan/features/feedback/presentation/feedback_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackDevice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final feedback = ref.watch(feedbackControllerProvider);
    final device = feedback.draft.device;
    return FeedbackSection(
      title: l10n.feedbackDeviceLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KoraListSection(
            margin: EdgeInsets.zero,
            children: [
              KoraSwitchItem(
                title: l10n.feedbackDeviceTitle,
                subtitle: device == null
                    ? l10n.feedbackDeviceOff
                    : l10n.feedbackDeviceOn,
                icon: Icons.phone_android_outlined,
                hue: KoraHue.slate,
                value: device != null,
                onChanged: feedback.sending
                    ? null
                    : (on) => ref
                          .read(feedbackControllerProvider.notifier)
                          .includeDevice(
                            on: on,
                            locale: Localizations.localeOf(context)
                                .toLanguageTag(),
                            textScale: MediaQuery.textScalerOf(context)
                                .scale(1),
                          ),
              ),
            ],
          ),
          if (device != null) ...[
            SizedBox(height: context.kora.spacing.sm),
            FeedbackQuote(text: l10n.feedbackDeviceText(device)),
          ],
        ],
      ),
    );
  }
}
