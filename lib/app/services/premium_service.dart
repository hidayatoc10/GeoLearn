import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PremiumService {
  static Future<bool> isPremium() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    if (!doc.exists) {
      return false;
    }

    final data = doc.data();

    final isPremium = data?["isPremium"] ?? false;

    final expired = data?["premiumExpired"];

    /// BUKAN PREMIUM
    if (!isPremium) {
      return false;
    }

    /// TIDAK ADA TANGGAL
    if (expired == null) {
      return false;
    }

    final expiredDate = (expired as Timestamp).toDate();

    /// SUDAH EXPIRED
    if (DateTime.now().isAfter(expiredDate)) {
      /// AUTO UPDATE FIREBASE
      await FirebaseFirestore.instance.collection("users").doc(uid).update({
        "isPremium": false,
      });

      return false;
    }

    return true;
  }

}
Future<void> checkAutoPremium() async {

  final user =
      FirebaseAuth.instance.currentUser;

  if (user == null) return;

  final uid = user.uid;

    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    final userDoc = await userRef.get();

    if (!userDoc.exists) return;

    final data = userDoc.data()!;

    final totalPoint = data['totalPoint'] ?? 0;

    final isPremium = data['isPremium'] ?? false;

    /// JIKA SUDAH PREMIUM
    if (isPremium) {
      final expired = data['premiumExpired'];

      if (expired != null) {
        final expireDate = (expired as Timestamp).toDate();

        /// PREMIUM HABIS
        if (DateTime.now().isAfter(expireDate)) {
          await userRef.update({'isPremium': false, 'premiumExpired': null});
        }
      }

      return;
    }

    /// AUTO CLAIM PREMIUM
    if (totalPoint >= 100) {
      final expiredDate = DateTime.now().add(const Duration(days: 2));

      await userRef.update({
        'isPremium': true,

        'premiumExpired': Timestamp.fromDate(expiredDate),

        /// RESET XP
        'totalPoint': 0,
      });
    }
  }

Future<void> checkReferralReward() async {
  final user = FirebaseAuth.instance.currentUser;

if (user == null) return;

final uid = user.uid;

  final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

  final userDoc = await userRef.get();

  if (!userDoc.exists) return;

  final data = userDoc.data()!;

  /// SUDAH CLAIM?
  if (data['isReferralRewarded'] == true) {
    return;
  }

  /// TIDAK ADA REFERRAL
  if (data['referredBy'] == null || data['referredBy'] == '') {
    return;
  }

  final totalPoint = data['totalPoint'] ?? 0;

  /// HARUS 20 XP
  if (totalPoint < 20) {
    return;
  }

  final referralCode = data['referredBy'];

  /// CARI OWNER REFERRAL
  final referralUser = await FirebaseFirestore.instance
      .collection('users')
      .where('referralCode', isEqualTo: referralCode)
      .limit(1)
      .get();

  if (referralUser.docs.isEmpty) {
    return;
  }

  final referralUid = referralUser.docs.first.id;

  /// =========================
  /// USER BARU
  /// =========================

  await userRef.update({
    'totalPoint': FieldValue.increment(10),

    'isReferralRewarded': true,
  });

  /// =========================
  /// OWNER REFERRAL
  /// =========================

  await FirebaseFirestore.instance.collection('users').doc(referralUid).update({
    'totalPoint': FieldValue.increment(10),

    'referralCount': FieldValue.increment(1),
  });
}
