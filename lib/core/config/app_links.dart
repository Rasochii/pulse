import 'package:url_launcher/url_launcher.dart';

/// Páginas públicas do Pulse, publicadas com a versão web (pasta `web/`).
abstract final class AppLinks {
  static const _base = 'https://rasochii.github.io/pulse';

  static const privacyPolicy = '$_base/privacidade.html';
  static const accountDeletion = '$_base/excluir-conta.html';

  /// Página do app na Play; no Android o link abre direto no app da loja.
  static const playStore =
      'https://play.google.com/store/apps/details?id=com.rasochii.pulse';

  /// O mesmo contato público da política de privacidade.
  static const contactEmail = 'rasochix@gmail.com';

  /// E-mail de sugestão já com assunto e a versão do app no corpo.
  ///
  /// Monta a query à mão: `Uri.queryParameters` troca espaço por `+`, e vários
  /// apps de e-mail mostram o `+` literal.
  static Uri feedbackEmail({required String appVersion}) => Uri(
    scheme: 'mailto',
    path: contactEmail,
    query:
        'subject=${Uri.encodeComponent('Pulse: sugestão ou problema')}'
        '&body=${Uri.encodeComponent('\n\n---\nVersão do app: $appVersion')}',
  );
}

/// Abre o link fora do app; devolve `false` se nada no aparelho abrir.
Future<bool> openExternalLink(String url) => openExternalUri(Uri.parse(url));

/// Como [openExternalLink], para URIs já montadas (ex.: `mailto:`).
Future<bool> openExternalUri(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
