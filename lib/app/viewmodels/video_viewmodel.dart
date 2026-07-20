import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/video_model.dart';
import 'package:golearn/app/services/premium_service.dart';

class VideoViewModel extends ChangeNotifier {
  final firestore = FirebaseFirestore.instance;

  int selectedSemester = 0;

  /// ====================
  /// CHANGE FILTER
  /// ====================

  void changeSemester(int semester) {
    selectedSemester = semester;

    notifyListeners();
  }

  /// ====================
  /// GET VIDEOS REALTIME
  /// ====================

  Stream<List<VideoModel>> getVideosRealtime() {
    return firestore.collection("videos").snapshots().map((snapshot) {
      final data = snapshot.docs.map((e) {
        return VideoModel.fromMap(e.id, e.data());
      }).toList();

      /// FILTER
      List<VideoModel> filtered = data;

      if (selectedSemester == 1) {
        filtered = data.where((e) {
          return e.semester == 1;
        }).toList();
      }

      if (selectedSemester == 2) {
        filtered = data.where((e) {
          return e.semester == 2;
        }).toList();
      }

      filtered.sort((a, b) => a.order.compareTo(b.order));

      return filtered;
    });
  }

  /// ====================
  /// CHECK PREMIUM
  /// ====================

  Future<bool> isPremiumUser() async {
    final userDoc = await firestore
        .collection("users")
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .get();

    return userDoc.data()?["isPremium"] ?? false;
  }

  /// ====================
  /// SAVE PROGRESS VIDEO
  /// ====================
  Future<void> completeVideo({required String videoId}) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final videoRef = firestore
        .collection("user_progress")
        .doc(uid)
        .collection("video_progress")
        .doc(videoId);

    final doc = await videoRef.get();

    if (!doc.exists) return;

    final data = doc.data();

    final alreadyFinished = data?['isFinished'] == true;

    /// JIKA SUDAH
    if (alreadyFinished) {
      return;
    }

    /// UPDATE FINISHED
    await videoRef.update({"isFinished": true, "completedAt": Timestamp.now()});

    /// TAMBAH XP
    await firestore.collection("users").doc(uid).update({
      "totalPoint": FieldValue.increment(3),
    });
    await checkReferralReward();
  }

  Future<void> saveProgress({
    required String videoId,

    required double progress,

    required int position,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await firestore
        .collection("user_progress")
        .doc(uid)
        .collection("video_progress")
        .doc(videoId)
        .set({
          "videoId": videoId,

          "progress": progress,

          "position": position,

          "updatedAt": Timestamp.now(),
        }, SetOptions(merge: true));
  }

  /// ====================
  /// GET PROGRESS
  /// ====================

  Stream<double> getProgress(String videoId) {
    return firestore
        .collection("user_progress")
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection("video_progress")
        .doc(videoId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) {
            return 0.0;
          }

          return (doc.data()?["progress"] ?? 0.0).toDouble();
        });
  }
}
