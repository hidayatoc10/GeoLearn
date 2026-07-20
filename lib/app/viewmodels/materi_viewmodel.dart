import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/bab_model.dart';
import '../models/materials_model.dart';

class MateriViewModel extends ChangeNotifier {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// =========================
  /// USER
  /// =========================

  String get uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return "";
    }

    return user.uid;
  }

  /// =========================
  /// STATE
  /// =========================

  int selectedSemester = 1;

  BabModel? selectedBab;

  List<BabModel> babList = [];

  List<MaterialModel> materialList = [];

  Map<String, double> progressMap = {};

  /// =========================
  /// CHANGE SEMESTER
  /// =========================

  Future<void> changeSemester(int semester) async {
    selectedSemester = semester;

    await getBab();
  }

  /// =========================
  /// GET BAB
  /// =========================

  Future<void> getBab() async {
    final result = await firestore
        .collection("bab")
        .where("semester", isEqualTo: selectedSemester)
        .get();

    babList = result.docs.map((e) {
      return BabModel.fromMap(e.id, e.data());
    }).toList();

    /// SORT
    babList.sort((a, b) => a.order.compareTo(b.order));

    /// AUTO SELECT FIRST BAB
    if (babList.isNotEmpty) {
      await selectBab(babList.first);
    }

    notifyListeners();
  }

  /// =========================
  /// SELECT BAB
  /// =========================

  Future<void> selectBab(BabModel bab) async {
    selectedBab = bab;

    notifyListeners();

    /// LOAD PROGRESS
    await loadProgress();
  }

  /// =========================
  /// REALTIME MATERIALS
  /// =========================
  Future<void> getBabById(String babId) async {
    final result = await firestore.collection("bab").doc(babId).get();

    if (!result.exists) return;

    selectedBab = BabModel.fromMap(result.id, result.data()!);

    await loadProgress();

    notifyListeners();
  }

  Stream<List<MaterialModel>> getMaterialsRealtime(String babId) {
    return firestore
        .collection("materi")
        .where("babId", isEqualTo: babId)
        .snapshots()
        .map((snapshot) {
          final data = snapshot.docs.map((e) {
            return MaterialModel.fromMap(e.id, e.data());
          }).toList();

          /// SORT
          data.sort((a, b) => a.order.compareTo(b.order));

          return data;
        });
  }

  /// =========================
  /// LOAD USER PROGRESS
  /// =========================

  Future<void> loadProgress() async {
    if (uid.isEmpty) return;

    progressMap.clear();

    final result = await firestore
        .collection("user_progress")
        .doc(uid)
        .collection("pdf_progress")
        .get();

    for (var doc in result.docs) {
      final totalPage = doc["totalPage"] ?? 1;

      final currentPage = doc["currentPage"] ?? 0;

      final progress = currentPage / totalPage;

      progressMap[doc.id] = progress;
    }

    notifyListeners();
  }

  /// =========================
  /// CHECK PREMIUM
  /// =========================

  Future<bool> isUserPremium() async {
    if (uid.isEmpty) {
      return false;
    }

    final userDoc = await firestore.collection("users").doc(uid).get();

    return userDoc.data()?["isPremium"] ?? false;
  }
}
