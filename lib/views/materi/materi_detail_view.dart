import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/xp_service.dart';
import 'package:golearn/app/widgets/shimmer/materi_detail_shimmer.dart';
import 'package:golearn/views/materi/materi_sub_view.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import '../../app/models/bab_model.dart';
import '../../app/models/materials_model.dart';
import '../../app/services/toast_service.dart';
import 'pdf_view.dart';

class DetailMateriView extends StatefulWidget {
  final MaterialModel material;

  const DetailMateriView({super.key, required this.material});

  @override
  State<DetailMateriView> createState() => _DetailMateriViewState();
}

class _DetailMateriViewState extends State<DetailMateriView> {
  final PageController _pageController = PageController();
  Future<void> downloadPdf(
    BuildContext context,
    String url,
    String title,
  ) async {
    final status = await Permission.storage.request();

    if (!status.isGranted) {
      ToastService.showToast(
        context,
        backgroundColor: Colors.red[900]!,
        message: 'Izin penyimpanan ditolak',
      );
      return;
    }

    FileDownloader.downloadFile(
      url: url,

      name: '$title.pdf',

      onDownloadCompleted: (path) {
        ToastService.showToast(
          context,
          backgroundColor: const Color(0xFF0A2A7A),
          message: 'Materi berhasil diunduh',
        );
      },

      onDownloadError: (error) {
        ToastService.showToast(
          context,
          backgroundColor: Colors.red[900]!,
          message: 'Gagal mengunduh materi',
        );
      },
    );
  }

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("bab")
          .doc(widget.material.babId)
          .snapshots(),

      builder: (context, babSnapshot) {
        if (!babSnapshot.hasData) {
          return const Scaffold(body: MateriDetailShimmer());
        }

        final bab = BabModel.fromMap(
          babSnapshot.data!.id,

          babSnapshot.data!.data() as Map<String, dynamic>,
        );

        return Scaffold(
          backgroundColor: Colors.white,

          appBar: AppBar(
            centerTitle: true,

            title: Text(
              bab.title,

              style: const TextStyle(
                fontFamily: 'Poppins',

                fontSize: 16,

                fontWeight: FontWeight.w600,

                color: Color(0xFF0A2A7A),
              ),
            ),

            backgroundColor: Colors.transparent,

            elevation: 0,

            scrolledUnderElevation: 0,

            leading: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },

              child: const Icon(
                Icons.arrow_back_ios_new_rounded,

                size: 20,
                color: Color(0xFF0A2A7A),
              ),
            ),

            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14),

                child: Image.asset(
                  'lib/assets/images/logo_1.png',

                  width: 34,

                  height: 34,
                ),
              ),
            ],
          ),

          body: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("materi")
                .doc(widget.material.id)
                .snapshots(),

            builder: (context, materialSnapshot) {
              if (!materialSnapshot.hasData) {
                return const MateriDetailShimmer();
              }

              final material = MaterialModel.fromMap(
                materialSnapshot.data!.id,

                materialSnapshot.data!.data() as Map<String, dynamic>,
              );

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      /// TITLE
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Expanded(
                            child: Text(
                              material.title,

                              style: const TextStyle(
                                fontFamily: 'Poppins',

                                fontSize: 12,

                                fontWeight: FontWeight.w600,

                                color: Color(0xFF0A2A7A),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          GestureDetector(
                            onTap: () async {
                              await downloadPdf(
                                context,
                                material.pdfUrl,
                                material.title,
                              );
                            },

                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,

                                vertical: 4,
                              ),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),

                                border: Border.all(
                                  color: const Color(0xFFD6D6D6),
                                ),
                              ),

                              child: const Text(
                                'Download materi',

                                style: TextStyle(
                                  fontFamily: 'Poppins',

                                  fontSize: 10,

                                  fontWeight: FontWeight.w500,

                                  color: Color(0xFF0A2A7A),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      /// IMAGE
                      GestureDetector(
                        onTap: () async {
                          /// TAMBAH XP

                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => PdfView(
                                pdfUrl: material.pdfUrl,

                                materialId: material.id,
                              ),
                            ),
                          );
                        },

                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),

                          child: CachedNetworkImage(
                            imageUrl: material.thumbnailUrl,

                            width: double.infinity,

                            height: 205,

                            fit: BoxFit.cover,

                            fadeInDuration: Duration.zero,

                            fadeOutDuration: Duration.zero,

                            memCacheWidth: 1200,

                            maxWidthDiskCache: 1200,

                            filterQuality: FilterQuality.low,

                            errorWidget: (context, url, error) {
                              return Image.network(
                                'https://picsum.photos/800/500',

                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      ExpandableDescription(text: material.description),

                      const SizedBox(height: 22),

                      const Text(
                        'Materi Lainnya',

                        style: TextStyle(
                          fontFamily: 'Poppins',

                          fontSize: 16,

                          fontWeight: FontWeight.w700,

                          color: Color(0xFF0A2A7A),
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// REALTIME MATERI
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("materi")
                            .where("babId", isEqualTo: material.babId)
                            .snapshots(),

                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const SizedBox();
                          }

                          final docs = snapshot.data!.docs;

                          /// BAGI PER 2
                          List<List<QueryDocumentSnapshot>> grouped = [];

                          for (int i = 0; i < docs.length; i += 2) {
                            grouped.add(docs.skip(i).take(2).toList());
                          }

                          return Column(
                            children: [
                              SizedBox(
                                height: 205,

                                child: PageView.builder(
                                  controller: _pageController,

                                  itemCount: grouped.length,

                                  onPageChanged: (index) {
                                    setState(() {
                                      currentIndex = index;
                                    });
                                  },

                                  itemBuilder: (context, index) {
                                    final items = grouped[index];

                                    return Row(
                                      children: items.map((item) {
                                        return Expanded(
                                          child: GestureDetector(
                                            onTap: () async {
                                              final isPremium =
                                                  await PremiumService.isPremium();

                                              if (item["isPremium"] == true &&
                                                  !isPremium) {
                                                ToastService.showToast(
                                                  // ignore: use_build_context_synchronously
                                                  context,
                                                  backgroundColor:
                                                      Colors.red[900]!,
                                                  message:
                                                      'Materi ini hanya untuk pengguna premium. Silakan upgrade untuk mengaksesnya.',
                                                );

                                                return;
                                              }

                                              Navigator.pushReplacement(
                                                // ignore: use_build_context_synchronously
                                                context,

                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      DetailMateriView(
                                                        material:
                                                            MaterialModel.fromMap(
                                                              item.id,

                                                              item.data()
                                                                  as Map<
                                                                    String,
                                                                    dynamic
                                                                  >,
                                                            ),
                                                      ),
                                                ),
                                              );
                                            },

                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                right: 8,
                                              ),

                                              decoration: BoxDecoration(
                                                color: Colors.white,

                                                borderRadius:
                                                    BorderRadius.circular(12),

                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE5E5E5,
                                                  ),
                                                ),
                                              ),

                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,

                                                children: [
                                                  Stack(
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            const BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    12,
                                                                  ),
                                                            ),

                                                        child: CachedNetworkImage(
                                                          imageUrl:
                                                              item["thumbnailUrl"],

                                                          width:
                                                              double.infinity,

                                                          height: 100,

                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),

                                                      /// PREMIUM BADGE
                                                      if (item["isPremium"] ==
                                                          true)
                                                        Positioned(
                                                          top: 8,

                                                          left: 8,

                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      10,

                                                                  vertical: 4,
                                                                ),

                                                            decoration:
                                                                BoxDecoration(
                                                                  color: Colors
                                                                      .white,

                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        20,
                                                                      ),
                                                                ),

                                                            child: const Text(
                                                              'Premium',

                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Poppins',

                                                                fontSize: 10,

                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,

                                                                color: Color(
                                                                  0xFFFF9800,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),

                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10,
                                                        ),

                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,

                                                      children: [
                                                        Text(
                                                          item["title"],

                                                          maxLines: 2,

                                                          overflow: TextOverflow
                                                              .ellipsis,

                                                          style:
                                                              const TextStyle(
                                                                fontFamily:
                                                                    'Poppins',

                                                                fontSize: 11,

                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,

                                                                color: Color(
                                                                  0xFF0A2A7A,
                                                                ),
                                                              ),
                                                        ),

                                                        const SizedBox(
                                                          height: 6,
                                                        ),

                                                        Text(
                                                          item["description"],

                                                          maxLines: 3,

                                                          overflow: TextOverflow
                                                              .ellipsis,

                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Poppins',

                                                            fontSize: 9,

                                                            color: Colors
                                                                .grey
                                                                .shade700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 14),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,

                                children: List.generate(
                                  grouped.length,

                                  (index) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),

                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),

                                    width: currentIndex == index ? 16 : 5,

                                    height: 5,

                                    decoration: BoxDecoration(
                                      color: currentIndex == index
                                          ? const Color(0xFF4F1970)
                                          : Colors.grey.shade300,

                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
