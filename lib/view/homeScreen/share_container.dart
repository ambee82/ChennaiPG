import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:who_we/constants/colorconstants.dart';

class ShareContainer extends StatefulWidget {
  const ShareContainer({super.key});

  @override
  State<ShareContainer> createState() => _ShareContainerState();
}

class _ShareContainerState extends State<ShareContainer> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border:
              Border.all(color: AppColors.app_primary_color.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fall in love with your\nnew place?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.app_primary_color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Join our community and share the app.\nSpread the word today!',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.app_primary_color,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    onPressed: shareApp,
                    icon: const Icon(Icons.share_rounded,
                        color: Colors.white, size: 20),
                    label: const Text(
                      'Share Now',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/chennai_pg.png',
                height: 110,
                width: 110,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> shareApp() async {
    try {
      final byteData = await rootBundle.load('assets/chennai_pg.png');
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/chennai_pg.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'We\'re thrilled to invite you to join our Chennai PG platform! 🎉\n\n'
            'Chennai PG offers a smarter and easier way to search for PGs in Chennai, '
            'built for both tenants and owners. From verified listings to owner-tenant ratings, '
            'there\'s a lot to explore. Experience the best of Chennai PG today!\n\n'
            '📲 Download here: https://play.google.com/store/apps/details?id=com.shersi.chennaipg',
        subject: 'Chennai PG',
      );
    } catch (e) {
      debugPrint("Error while sharing: $e");
    }
  }
}
