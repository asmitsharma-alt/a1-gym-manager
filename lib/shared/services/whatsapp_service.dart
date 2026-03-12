import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../data/models/member.dart';

class WhatsAppService {
  static Future<bool> sendExpiryReminder(Member member) async {
    final expiryStr = DateFormat('MMM dd, yyyy').format(member.expiryDate);
    final message = '''Hello ${member.name},
Your membership at A1 Gym will expire on $expiryStr.
Please renew your membership to continue training.''';

    // Clean phone number (remove spaces, dashes, etc.)
    String phone = member.phone.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Fallback: If no country code, assume +91 for India (as an example context)
    if (!phone.startsWith('+')) {
      if (phone.length == 10) {
        phone = '+91$phone'; 
      }
    }

    final urlStr = 'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';
    final uri = Uri.parse(urlStr);

    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      return false;
    }
  }
}
