import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_info.dart';
import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/link_opener.dart';
import '../../../core/providers.dart';

/// The installed version, read once at start-up.
final appVersionProvider = Provider<String>((ref) => '1.0.0');

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri,
      String plainAddress) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final opened = await ref.read(linkOpenerProvider).open(uri);
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: plainAddress));
    messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopiedInstead)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(fmtProvider);
    final version = ref.watch(appVersionProvider);
    final colors = context.colors;
    final type = context.type;

    return AppPage(
      title: l10n.settingsAbout,
      showBack: true,
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
            LayoutSize.of(context).gutter,
            Space.x6,
            LayoutSize.of(context).gutter,
            Space.x12),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.tile(96)),
              child: Image.asset(
                'assets/branding/app_icon.png',
                width: 96,
                height: 96,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(height: Space.x4),
          // The product name is never translated, so it always reads left to right.
          Text(
            AppInfo.name,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: type.titleL.copyWith(fontFamily: AppFonts.latin),
          ),
          const SizedBox(height: Space.x1),
          Text(
            fmt.digits(l10n.aboutVersion(version)),
            textAlign: TextAlign.center,
            style: type.bodyS.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: Space.x6),
          Text(
            l10n.aboutPrivacy,
            textAlign: TextAlign.center,
            style: type.body,
          ),
          const SizedBox(height: Space.x6),
          const Divider(),
          _AboutRow(
            icon: Ph.user,
            label: l10n.aboutMadeBy(AppInfo.developer),
          ),
          _AboutRow(
            icon: Ph.envelopeSimple,
            label: AppInfo.email,
            tooltip: l10n.aboutSendEmail,
            ltr: true,
            onTap: () => _open(context, ref,
                Uri(scheme: 'mailto', path: AppInfo.email), AppInfo.email),
          ),
          _AboutRow(
            icon: Ph.globe,
            label: AppInfo.websiteLabel,
            tooltip: l10n.aboutOpenWebsite,
            ltr: true,
            onTap: () => _open(
                context, ref, Uri.parse(AppInfo.website), AppInfo.website),
          ),
          _AboutRow(
            icon: Ph.scroll,
            label: l10n.aboutLicences,
            chevron: true,
            onTap: () => showLicensePage(
              context: context,
              applicationName: AppInfo.name,
              applicationVersion: version,
              applicationLegalese: fmt.digits(l10n.aboutCopyright(
                  '${AppInfo.copyrightYear}', AppInfo.developer)),
            ),
          ),
          const Divider(),
          const SizedBox(height: Space.x4),
          Text(
            fmt.digits(l10n.aboutCopyright(
                '${AppInfo.copyrightYear}', AppInfo.developer)),
            textAlign: TextAlign.center,
            style: type.bodyS.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.label,
    this.tooltip,
    this.onTap,
    this.ltr = false,
    this.chevron = false,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback? onTap;

  /// Addresses read left to right in every language.
  final bool ltr;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final link = onTap != null && !chevron;
    Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          AppIcon(icon, color: colors.inkMuted),
          const SizedBox(width: Space.x4),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                textDirection: ltr ? TextDirection.ltr : null,
                style: context.type.body
                    .copyWith(color: link ? colors.primary : colors.ink),
              ),
            ),
          ),
          if (chevron)
            AppIcon(Ph.caretRight,
                size: 16, color: colors.inkFaint),
        ],
      ),
    );
    if (onTap != null) {
      row = Semantics(
        link: link,
        button: !link,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.buttonAll,
          child: row,
        ),
      );
    }
    if (tooltip != null) row = Tooltip(message: tooltip, child: row);
    return row;
  }
}
