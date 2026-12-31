import 'package:url_launcher/url_launcher.dart';

import '../models/skill.dart';

class ContactService {
  ContactService({Future<bool> Function(Uri uri)? launcher})
      : _launcher = launcher ?? _defaultLaunch;

  final Future<bool> Function(Uri uri) _launcher;

  static Future<bool> _defaultLaunch(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<String?> callProvider(Skill skill) async {
    if (!skill.allowPhoneContact) {
      return 'This provider has disabled direct phone contact.';
    }
    final sanitized = skill.providerPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) {
      return 'No phone number is available for this provider.';
    }
    final uri = Uri(scheme: 'tel', path: sanitized);
    final launched = await _launcher(uri);
    return launched ? null : 'Could not open the phone dialer on this device.';
  }

  Future<String?> emailProvider(Skill skill) async {
    if (!skill.allowEmailContact) {
      return 'This provider has disabled direct email contact.';
    }
    final email = skill.providerEmail.trim();
    if (email.isEmpty || !email.contains('@')) {
      return 'No email address is available for this provider.';
    }
    final subject = Uri.encodeComponent('Skillora inquiry: ${skill.name}');
    final body = Uri.encodeComponent(
      'Hi ${skill.providerName},\n\n'
      'I found your "${skill.name}" listing on Skillora and would love to connect.\n\n'
      'Best regards,',
    );
    final uri = Uri.parse('mailto:$email?subject=$subject&body=$body');
    final launched = await _launcher(uri);
    return launched ? null : 'Could not open an email app on this device.';
  }
}
