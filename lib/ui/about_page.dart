import 'package:material_ui/material_ui.dart';

import '../app_info.dart';
import '../l10n/l10n.dart';
import '../state/app_controller.dart';
import 'theme.dart';

/// 關於：版本、原始碼與回報連結、贊助、授權。
class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    String? version;
    try {
      version = await widget.controller.api.getAppVersion();
    } catch (_) {
      // 查不到版本就不顯示。
    }
    if (mounted) setState(() => _version = version);
  }

  Future<void> _open(String url) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await widget.controller.api.openUrl(url);
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.aboutOpenFailed(url))),
      );
    }
  }

  void _showLicenses() {
    showLicensePage(
      context: context,
      applicationName: 'Lowbeam',
      applicationVersion: _version,
      applicationLegalese: 'GPL-3.0-only',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final version = _version;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lowbeam',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (version != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.aboutVersion(version),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  l10n.aboutPrivacy,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _SectionTitle(l10n.aboutSectionLinks),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.code_rounded),
                  title: Text(l10n.aboutSourceCode),
                  subtitle: const Text(kRepoUrl),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(kRepoUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(l10n.aboutReportIssue),
                  subtitle: const Text(kIssuesUrl),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(kIssuesUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.aboutPrivacyPolicy),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(kPrivacyUrl),
                ),
                if (!kPlayBuild)
                  ListTile(
                    leading: Icon(
                      Icons.favorite_rounded,
                      color: LowbeamColors.of(context).roamingFg,
                    ),
                    title: Text(l10n.aboutSponsor),
                    subtitle: const Text(kSponsorUrl),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _open(kSponsorUrl),
                  ),
              ],
            ),
          ),
          _SectionTitle(l10n.aboutSectionLicense),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.balance_rounded),
                  title: Text(l10n.aboutLicenseName),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.aboutOssLicenses),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showLicenses,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8, left: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}
