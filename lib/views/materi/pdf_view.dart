import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfView extends StatefulWidget {
  final String pdfUrl;

  final String materialId;

  const PdfView({super.key, required this.pdfUrl, required this.materialId});

  @override
  State<PdfView> createState() => _PdfViewState();
}

class _PdfViewState extends State<PdfView> {
  final PdfViewerController controller = PdfViewerController();

  int currentPage = 1;

  int totalPage = 0;

  bool isLoaded = false;

  String get uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return "";
    }

    return user.uid;
  }

  @override
  void initState() {
    super.initState();

    loadProgress();
  }

  /// =========================
  /// LOAD PROGRESS
  /// =========================

  Future<void> loadProgress() async {
    final doc = await FirebaseFirestore.instance
        .collection("user_progress")
        .doc(uid)
        .collection("pdf_progress")
        .doc(widget.materialId)
        .get();

    if (doc.exists) {
      final savedPage = doc["currentPage"] ?? 1;

      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          controller.jumpToPage(savedPage);
        }
      });
    }
  }

  /// =========================
  /// SAVE PROGRESS
  /// =========================

  Future<void> saveProgress() async {
    if (uid.isEmpty) return;

    if (totalPage == 0) return;

    final progress = currentPage / totalPage;

    final isFinished = progress >= 1;

    /// SAVE PDF PROGRESS
    await FirebaseFirestore.instance
        .collection("user_progress")
        .doc(uid)
        .collection("pdf_progress")
        .doc(widget.materialId)
        .set({
          "currentPage": currentPage,

          "totalPage": totalPage,

          "progress": progress,

          "isFinished": isFinished,

          "updatedAt": Timestamp.now(),
        });

    /// =========================
    /// TAMBAH XP
    /// =========================

    if (isFinished) {
      final progressRef = FirebaseFirestore.instance.collection(
        'user_progress',
      );

      /// CEK SUDAH DAPAT XP?
      final existing = await progressRef
          .where('uid', isEqualTo: uid)
          .where('materiId', isEqualTo: widget.materialId)
          .get();

      /// JIKA BELUM
      if (existing.docs.isEmpty) {
        /// SAVE COMPLETED
        await progressRef.add({
          'uid': uid,

          'materiId': widget.materialId,

          'completedMateri': true,

          'updatedAt': Timestamp.now(),
        });

        /// TAMBAH XP USER
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'totalPoint': FieldValue.increment(2),
        });
        await checkReferralReward();
      }
    }
  }

  @override
  void dispose() {
    saveProgress();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,

        elevation: 0,

        centerTitle: true,

        leading: IconButton(
          icon: const Icon(
            color: Color(0xFF0A2A7A),
            Icons.arrow_back_ios_new_rounded,
          ),

          onPressed: () async {
            await saveProgress();

            if (mounted) {
              // ignore: deprecated_member_use, use_build_context_synchronously
              Navigator.pop(context);
            }
          },
        ),

        title: Text(
          totalPage == 0 ? "Loading..." : "$currentPage / $totalPage",

          style: const TextStyle(
            fontFamily: 'Poppins',

            fontSize: 14,

            fontWeight: FontWeight.w600,
            color: Color(0xFF0A2A7A),
          ),
        ),
      ),

      body: SfPdfViewer.network(
        
        widget.pdfUrl,

        controller: controller,

        pageSpacing: 2,

        canShowScrollHead: true,

        canShowScrollStatus: true,

        onDocumentLoaded: (details) {
          setState(() {
            totalPage = details.document.pages.count;

            isLoaded = true;
          });
        },

        onPageChanged: (details) {
          currentPage = details.newPageNumber;

          setState(() {});

          /// AUTO SAVE
          saveProgress();
        },

        onDocumentLoadFailed: (details) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(details.description)));
        },
      ),
    );
  }
}
