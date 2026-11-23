import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/remote_config_service.dart';
import '../core/constants/app_colors.dart';
import '../core/services/app_info_service.dart';
import '../features/settings/help_support_data.dart';
import '../l10n/app_localizations.dart';

/// The legal documents: Terms of Service, Privacy Policy and the open source
/// licenses. Shared by About, Sign up, the legal re-consent screen and
/// Privacy & Security.
///
/// The licenses open Flutter's own license page (the real list of what the app
/// uses). The Terms and the Privacy Policy are published online: the address is
/// a Remote Config value (`terms_url` / `privacy_url`). Until one is set the
/// sheet says honestly that the text is not in the app yet and where to ask for
/// a copy; it never shows made-up text in its place.
class LegalDocSheet extends StatelessWidget {
  const LegalDocSheet({super.key, required this.id, this.url, this.openUrl});

  /// `terms` or `privacy` (`licenses` opens the license page, not this sheet).
  final String id;

  /// Where the full text is published (null or not an https address: the sheet
  /// says it is not available yet).
  final String? url;

  /// For tests: opens the address (false = could not be opened).
  @visibleForTesting
  final Future<bool> Function(Uri uri)? openUrl;

  /// Opens the document `terms`, `privacy` or `licenses`.
  static Future<void> show(BuildContext context, String id) {
    if (id == 'licenses') {
      showLicensePage(
        context: context,
        applicationName: AppLocalizations.of(context).aboutAppName,
        applicationVersion: AppInfoService.instance.version,
      );
      return Future<void>.value();
    }
    final config = RemoteConfigService.instance;
    final address = id == 'terms' ? config.termsUrl : config.privacyUrl;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => LegalDocSheet(id: id, url: address),
    );
  }

  /// The address if it is a usable https link.
  static Uri? validUrl(String? value) {
    final uri = Uri.tryParse((value ?? '').trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened =
          await (openUrl ??
              (u) => launchUrl(u, mode: LaunchMode.externalApplication))(uri);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.legalDocOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = id == 'terms' ? l10n.aboutTerms : l10n.aboutPrivacy;
    final link = validUrl(url);

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.reportChipHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        key: const Key('legal-title'),
                        style: const TextStyle(
                          color: AppColors.permissionsHeader,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.permissionsChipFill,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.permissionsSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: link != null
                        ? _published(context, l10n, link)
                        : Text(
                            l10n.legalDocUnavailable(
                              HelpSupportData.supportEmail,
                            ),
                            key: const Key('legal-unavailable'),
                            style: const TextStyle(
                              color: AppColors.assistantNoteText,
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  key: const Key('legal-done'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.formAccent,
                    foregroundColor: AppColors.surface,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.aboutDone,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _published(BuildContext context, AppLocalizations l10n, Uri link) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.legalDocPublished,
          key: const Key('legal-published'),
          style: const TextStyle(
            color: AppColors.assistantNoteText,
            fontSize: 14,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('legal-open'),
          onPressed: () => _open(context, link),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          label: Text(l10n.legalDocOpen),
        ),
      ],
    );
  }
}
