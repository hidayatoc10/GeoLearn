import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class XPService {
  /// TAMBAH XP
  static Future<void> addXP(int xp) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    final snapshot = await userRef.get();

    final data = snapshot.data() ?? {};

    int currentXP = data['totalPoint'] ?? 0;

    currentXP += xp;

    /// AUTO PREMIUM
    if (currentXP >= 100) {
      await userRef.update({
        'totalPoint': 0,

        'isPremium': true,

        'premiumExpiredAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 2)),
        ),
      });
    } else {
      await userRef.update({'totalPoint': currentXP});
    }
  }
}
