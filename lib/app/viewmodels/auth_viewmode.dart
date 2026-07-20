import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth auth = FirebaseAuth.instance;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  UserModel? currentUser;

  Stream<DocumentSnapshot> getUserStream() {
    return firestore.collection("users").doc(auth.currentUser!.uid).snapshots();
  }

  bool isLoading = false;

  get state => null;
  String generateReferralCode(String name) {
    final random = Random();

    final number = 100000 + random.nextInt(900000);

    return "${name.substring(0, 3).toUpperCase()}$number";
  }

  /// REGISTER
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required int npsn,
    String referredBy = "",
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      /// VALIDASI REFERRAL DULU
      if (referredBy.isNotEmpty) {
        QuerySnapshot referralQuery = await firestore
            .collection("users")
            .where("referralCode", isEqualTo: referredBy)
            .get();

        if (referralQuery.docs.isEmpty) {
          isLoading = false;
          notifyListeners();

          return "Kode referral tidak valid";
        }
      }

      /// BARU CREATE AUTH
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        String referralCode = generateReferralCode(name);

        UserModel userModel = UserModel(
          uid: user.uid,
          name: name,
          email: email,

          npsn: npsn,

          role: "user",

          kelas: 10,
          semester: 1,

          referralCode: referralCode,
          referredBy: referredBy,

          referralCount: 0,
          totalPoint: 0,

          isPremium: false,
          premiumExpired: null,

          createdAt: Timestamp.now(),
          isReferralRewarded: false,
        );

        await firestore
            .collection("users")
            .doc(user.uid)
            .set(userModel.toMap());
      }

      isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      notifyListeners();

      return e.message;
    }
  }

  /// LOGIN
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      await auth.signInWithEmailAndPassword(email: email, password: password);

      isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      notifyListeners();

      return e.message;
    }
  }

  Future<String> getCurrentUserRole() async {
    User? user = auth.currentUser;

    if (user == null) return "user";

    DocumentSnapshot doc = await firestore
        .collection("users")
        .doc(user.uid)
        .get();

    return doc["role"] ?? "user";
  }

  /// GOOGLE LOGIN
  Future<String?> signInWithGoogle() async {
    try {
      isLoading = true;
      notifyListeners();

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        isLoading = false;
        notifyListeners();

        return "Login dibatalkan";
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await auth.signInWithCredential(
        credential,
      );

      User? user = userCredential.user;

      if (user != null) {
        DocumentSnapshot doc = await firestore
            .collection("users")
            .doc(user.uid)
            .get();

        if (!doc.exists) {
          UserModel userModel = UserModel(
            uid: user.uid,
            name: user.displayName ?? "",
            email: user.email ?? "",

            npsn: null,
            role: "user",

            kelas: 10,
            semester: 1,

            referralCode: generateReferralCode(user.displayName ?? "USER"),

            referredBy: "",

            referralCount: 0,
            totalPoint: 0,

            isPremium: false,
            premiumExpired: null,

            createdAt: Timestamp.now(),
            isReferralRewarded: false,
          );

          await firestore
              .collection("users")
              .doc(user.uid)
              .set(userModel.toMap());
        }
      }

      isLoading = false;
      notifyListeners();

      return null;
    } catch (e) {
      isLoading = false;
      notifyListeners();

      return e.toString();
    }
  }

  /// LUPA PASSWORD
  Future<String?> forgotPassword({required String email}) async {
    try {
      isLoading = true;
      notifyListeners();

      await auth.sendPasswordResetEmail(email: email);

      isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      notifyListeners();

      return e.message;
    }
  }

  /// LOGOUT
  Future<void> logout() async {
    await GoogleSignIn().signOut();

    await auth.signOut();
  }

  Future<bool> isProfileCompleted() async {
    User? user = auth.currentUser;

    if (user == null) {
      return false;
    }

    DocumentSnapshot doc = await firestore
        .collection("users")
        .doc(user.uid)
        .get();

    final data = doc.data() as Map<String, dynamic>;

    return data["npsn"] != null;
  }

  Future<Map<String, dynamic>> getUserStatus() async {
    User? user = auth.currentUser;

    if (user == null) {
      return {"isLoggedIn": false, "profileCompleted": false, "role": "user"};
    }

    DocumentSnapshot doc = await firestore
        .collection("users")
        .doc(user.uid)
        .get();

    final data = doc.data() as Map<String, dynamic>;

    return {
      "isLoggedIn": true,
      "profileCompleted": data["npsn"] != null,
      "role": data["role"] ?? "user",
    };
  }
}
