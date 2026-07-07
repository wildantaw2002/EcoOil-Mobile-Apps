import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  // Nomor telepon admin atau pengepul (dummy)
  static const String adminPhoneNumber = '6281234567890';

  static Future<void> launchWhatsApp(String message, {String? phoneNumber}) async {
    final targetNumber = phoneNumber ?? adminPhoneNumber;
    
    // Format wa.me memerlukan format internasional tanpa tanda + 
    // Contoh: 6281234567890
    final url = Uri.parse('https://wa.me/$targetNumber?text=${Uri.encodeComponent(message)}');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Tidak dapat membuka WhatsApp. Pastikan aplikasi WhatsApp sudah terinstal.';
    }
  }
}
