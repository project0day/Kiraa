import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/kira_icon.dart';
import '../../shared/widgets/kira_widgets.dart';

/// Where support goes. The README files list the same addresses.
abstract final class SupportLinks {
  static final Uri kofi = Uri.https('ko-fi.com', '/project0day');
  static const String eth = '0xfFf9ADb3C3043B1ACdbA7A03390d3d290466698f';
  static const String btc = 'bc1qlp2l088jrcj9k970ngrdst2y6ep7st3pqydnt7';
  static const String gram = 'UQAvfvh141q7M2ZmPE6YCmTFQW6pdoUXVTGrM2YBpt4iqOBF';

  /// Goes with every transfer to [gram].
  static const String gramComment = '126120282';
}

/// A quiet invitation to support the author. Shown only on the About page.
class SupportCards extends StatelessWidget {
  const SupportCards({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      children: [
        _Tile(
          icon: KiraIcons.coffee,
          title: s.supportTitle,
          body: s.supportBody,
          footer: 'ko-fi.com/project0day',
          onTap: () => launchUrl(SupportLinks.kofi, mode: LaunchMode.externalApplication),
        ),
        const SizedBox(height: 10),
        _Tile(
          icon: KiraIcons.wallet,
          title: s.cryptoTitle,
          footer: 'ETH · BTC · Gram',
          onTap: () => _showWallets(context),
        ),
      ],
    );
  }

  Future<void> _showWallets(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useRootNavigator: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => const _WalletSheet(),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.footer,
    required this.onTap,
    this.body,
  });

  final String icon;
  final String title;
  final String? body;
  final String footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = context.kira.accentGold;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppInsets.l),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppStyles.body(context, 15, w: FontWeight.w700)),
                if (body != null) ...[
                  const SizedBox(height: 4),
                  Text(body!, style: AppStyles.muted(context, 12.5, h: 1.5)),
                ],
                const SizedBox(height: 4),
                Text(
                  footer,
                  textDirection: TextDirection.ltr,
                  style: AppStyles.body(context, 12.5, w: FontWeight.w600).copyWith(color: gold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          KiraIcon(KiraIcons.next, size: 15, color: gold),
        ],
      ),
    );
  }
}

class _WalletSheet extends StatefulWidget {
  const _WalletSheet();

  @override
  State<_WalletSheet> createState() => _WalletSheetState();
}

class _WalletSheetState extends State<_WalletSheet> {
  String? _copied;

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) setState(() => _copied = value);
  }

  Widget _row(String label, String value) {
    final s = S.of(context);
    final gold = context.kira.accentGold;
    final done = _copied == value;
    return Semantics(
      button: true,
      hint: done ? s.copied : s.copy,
      child: SurfaceCard(
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.symmetric(horizontal: AppInsets.l, vertical: 14),
        onTap: () => _copy(value),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(done ? s.copied : label,
                      style: AppStyles.body(context, 13, w: FontWeight.w700).copyWith(color: gold)),
                  const SizedBox(height: 4),
                  Text(value,
                      textDirection: TextDirection.ltr,
                      style: AppStyles.body(context, 13, h: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            KiraIcon(done ? KiraIcons.check : KiraIcons.copy, size: 20, color: gold),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppInsets.xxl, 0, AppInsets.xxl, AppInsets.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.cryptoTitle, style: AppStyles.body(context, 18, w: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(s.cryptoHint, style: AppStyles.muted(context, 12.5, h: 1.5)),
            const SizedBox(height: AppInsets.l),
            _row('Ethereum (ETH)', SupportLinks.eth),
            const SizedBox(height: 10),
            _row('Bitcoin (BTC)', SupportLinks.btc),
            const SizedBox(height: 10),
            _row('Gram (TON)', SupportLinks.gram),
            const SizedBox(height: 10),
            _row(s.gramComment, SupportLinks.gramComment),
            const SizedBox(height: 10),
            Text(s.gramCommentHint, style: AppStyles.muted(context, 12.5, h: 1.5)),
          ],
        ),
      ),
    );
  }
}
