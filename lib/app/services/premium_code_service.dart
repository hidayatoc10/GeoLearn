import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PremiumCodeService {
  static Future<String> claimCode(String code) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final query = await FirebaseFirestore.instance
          .collection('premium_codes')
          .where('code', isEqualTo: code.trim())
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return 'Kode tidak ditemukan';
      }

      final voucherDoc = query.docs.first;
      final data = voucherDoc.data();

      final bool isActive = data['isActive'] ?? false;

      if (!isActive) {
        return 'Kode sudah tidak aktif';
      }

      final int maxUsers = (data['maxUsers'] as num?)?.toInt() ?? 1;

      final int usedCount = (data['usedCount'] as num?)?.toInt() ?? 0;

      if (usedCount >= maxUsers) {
        return 'Kuota kode sudah habis';
      }

      final List usedBy = List.from(data['usedBy'] ?? []);

      if (usedBy.contains(uid)) {
        return 'Anda sudah pernah menggunakan kode ini';
      }

      final int duration = (data['duration'] as num?)?.toInt() ?? 1;

      final String durationType = (data['durationType'] ?? 'days').toString();

      DateTime expiredDate;

      if (durationType == 'hours') {
        expiredDate = DateTime.now().add(Duration(hours: duration));
      } else {
        expiredDate = DateTime.now().add(Duration(days: duration));
      }

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'isPremium': true,
        'premiumStatus': 'approved',
        'premiumExpired': Timestamp.fromDate(expiredDate),
        'premiumApprovedSeen': false,
      });

      await voucherDoc.reference.update({
        'usedCount': FieldValue.increment(1),
        'usedBy': FieldValue.arrayUnion([uid]),
      });

      return 'success';
    } catch (e) {
      print('ERROR CLAIM PREMIUM: $e');
      return 'Terjadi kesalahan: $e';
    }
  }
}
