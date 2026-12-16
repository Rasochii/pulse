import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_links.dart';
import '../../../core/presentation/widgets/glass_panel.dart';
import '../../../core/presentation/widgets/pulse_snackbar.dart';
import '../../../core/rating/review_prompt.dart';
import '../../../core/theme/app_colors.dart';

/// Avaliar na Play, indicar para alguém e mandar sugestão (aba Perfil).
class SupportPulsePanel extends StatelessWidget {
  const SupportPulsePanel({super.key, this.showRate});

  /// Padrão: só no Android, onde o app está na Play.
  final bool? showRate;

  static const shareText =
      'Estou usando o Pulse para acompanhar meus hábitos e meu humor. '
      'Experimenta: ${AppLinks.playStore}';

  Future<void> _rate(BuildContext context) async {
    if (await openExternalLink(AppLinks.playStore)) return;
    if (!context.mounted) return;
    showPulseSnackBar(
      context,
      'Não foi possível abrir a Play Store.',
      kind: PulseSnackKind.error,
    );
  }

  Future<void> _share(BuildContext context) async {
    // No iPad a janela de compartilhar precisa de um ponto de origem.
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: 'Pulse: hábitos e humor',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      showPulseSnackBar(
        context,
        'Não foi possível abrir o compartilhamento.',
        kind: PulseSnackKind.error,
      );
    }
  }

  Future<void> _sendFeedback(BuildContext context) async {
    var version = 'desconhecida';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version} (${info.buildNumber})';
    } catch (_) {}
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    final opened = await openExternalUri(
      AppLinks.feedbackEmail(appVersion: '$version, $platform'),
    );
    if (opened) return;
    // Sem app de e-mail: deixa o endereço pronto para colar.
    await Clipboard.setData(const ClipboardData(text: AppLinks.contactEmail));
    if (!context.mounted) return;
    showPulseSnackBar(
      context,
      'Nenhum app de e-mail abriu. O endereço ${AppLinks.contactEmail} '
      'foi copiado.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(4),
      // O fundo do GlassPanel esconderia o efeito de toque dos ListTile.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            if (showRate ?? kInAppReviewSupported)
              ListTile(
                leading: Icon(
                  Icons.star_outline_rounded,
                  color: PulseColors.accent,
                ),
                title: const Text('Avaliar o Pulse'),
                subtitle: const Text(
                  'Sua nota na Play ajuda outras pessoas a encontrar o app.',
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => _rate(context),
              ),
            Builder(
              builder: (tileContext) => ListTile(
                leading: Icon(Icons.share_outlined, color: PulseColors.accent),
                title: const Text('Indicar para um amigo'),
                subtitle: const Text(
                  'Mande o link do Pulse pelo WhatsApp, e-mail ou onde preferir.',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _share(tileContext),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.mail_outline_rounded,
                color: PulseColors.accent,
              ),
              title: const Text('Enviar sugestão ou problema'),
              subtitle: const Text('Fale direto com quem faz o Pulse.'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 20),
              onTap: () => _sendFeedback(context),
            ),
          ],
        ),
      ),
    );
  }
}
