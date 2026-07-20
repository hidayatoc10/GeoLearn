import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/bab_model.dart';
import 'package:golearn/app/models/materials_model.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/materi_sub_shimmer.dart';
import 'package:provider/provider.dart';

import '../../app/viewmodels/materi_viewmodel.dart';
import 'materi_detail_view.dart';

class MateriSubView extends StatefulWidget {
  final String babId;

  const MateriSubView({super.key, required this.babId});

  @override
  State<MateriSubView> createState() => _MateriSubViewState();
}

class _MateriSubViewState extends State<MateriSubView> {
  @override
void initState() {
  super.initState();

  Future.microtask(() {
    context.read<MateriViewModel>().loadProgress();
  });

  FirebaseFirestore.instance
      .collection("bab")
      .doc(widget.babId)
      .get()
      .then((doc) {
    if (doc.exists) {
      final image = doc["coverImage"];

      precacheImage(
        CachedNetworkImageProvider(image),
        context,
      );
    }
  });
}

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<MateriViewModel>(context);

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("bab")
          .doc(widget.babId)
          .snapshots(),

      builder: (context, babSnapshot) {
        if (!babSnapshot.hasData) {
          return const Scaffold(body: MateriSubShimmer());
        }
        final babData = babSnapshot.data!;

        if (!babData.exists) {
          return const Scaffold(
            body: Center(child: Text("Bab tidak ditemukan")),
          );
        }

        final bab = BabModel.fromMap(
          babData.id,

          babData.data() as Map<String, dynamic>,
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

          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  /// IMAGE
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),

                    child: CachedNetworkImage(
                      imageUrl: bab.coverImage,
                      height: 210,
                      width: double.infinity,
                      fit: BoxFit.cover,

                      fadeInDuration: Duration.zero,
                      fadeOutDuration: Duration.zero,

                      placeholder: (context, url) {
                        return Container(color: Colors.grey.shade200);
                      },

                      errorWidget: (context, url, error) {
                        return const Icon(Icons.image);
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// DESCRIPTION
                  ExpandableDescription(text: bab.description),

                  const SizedBox(height: 18),

                  const Text(
                    'Materi Pembelajaran',

                    style: TextStyle(
                      fontFamily: 'Poppins',

                      fontSize: 13,

                      fontWeight: FontWeight.w600,

                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// REALTIME MATERIAL
                  StreamBuilder<List<MaterialModel>>(
                    stream: vm.getMaterialsRealtime(widget.babId),

                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Column(
                          children: List.generate(
                            4,
                            (index) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              height: 55,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        );
                      }

                      final materials = snapshot.data!;

                      if (materials.isEmpty) {
                        return Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(20),

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),

                            border: Border.all(color: Colors.grey.shade300),
                          ),

                          child: const Center(
                            child: Text(
                              "Belum ada materi",

                              style: TextStyle(fontFamily: 'Poppins'),
                            ),
                          ),
                        );
                      }

                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),

                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(12),

                          border: Border.all(color: Colors.grey.shade300),
                        ),

                        child: ListView.builder(
                          itemCount: materials.length,

                          shrinkWrap: true,

                          physics: const NeverScrollableScrollPhysics(),

                          itemBuilder: (context, index) {
                            final item = materials[index];

                            final progress = vm.progressMap[item.id] ?? 0.0;

                            return GestureDetector(
                              onTap: () async {
                                final user = FirebaseAuth.instance.currentUser;

                                if (user == null) {
                                  return;
                                }

                                final isPremium =
                                    await PremiumService.isPremium();

                                if (item.isPremium && !isPremium) {
                                  ToastService.showToast(
                                    // ignore: deprecated_member_use, use_build_context_synchronously
                                    context,
                                    backgroundColor: Colors.red[900]!,
                                    message:
                                        'Materi ini hanya untuk pengguna premium. Silakan upgrade untuk mengaksesnya.',
                                  );

                                  return;
                                }

                                Navigator.push(
                                  // ignore: deprecated_member_use, use_build_context_synchronously
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailMateriView(material: item),
                                  ),
                                ).then((_) {
                                  vm.loadProgress();
                                });
                              },

                              child: Container(
                                color: Colors.transparent,

                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),

                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    ProgressNumberBox(
                                      number: (index + 1).toString().padLeft(
                                        2,
                                        '0',
                                      ),

                                      progress: progress,

                                      isLast: index == materials.length - 1,
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 4),

                                        child: Text(
                                          item.title,

                                          style: const TextStyle(
                                            fontFamily: 'Poppins',

                                            fontSize: 11,

                                            fontWeight: FontWeight.w500,

                                            color: Colors.black87,

                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),

                                      child: Text(
                                        item.isPremium ? 'Premium' : 'Gratis',

                                        style: TextStyle(
                                          fontFamily: 'Poppins',

                                          fontSize: 11,

                                          fontWeight: FontWeight.w600,

                                          color: item.isPremium
                                              ? Colors.orange
                                              : Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// =======================================
/// EXPANDABLE DESCRIPTION
/// =======================================

class ExpandableDescription extends StatefulWidget {
  final String text;

  const ExpandableDescription({super.key, required this.text});

  @override
  State<ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<ExpandableDescription> {
  bool isExpanded = false;

  bool showButton = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final textSpan = TextSpan(
      text: widget.text,

      style: TextStyle(
        fontFamily: 'Poppins',

        fontSize: 12,

        height: 1.7,

        color: Colors.grey.shade800,
      ),
    );

    final tp = TextPainter(
      text: textSpan,

      maxLines: 4,

      textDirection: TextDirection.ltr,
    );

    tp.layout(maxWidth: MediaQuery.of(context).size.width - 36);

    showButton = tp.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          widget.text,

          maxLines: isExpanded ? null : 4,

          overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,

          style: TextStyle(
            fontFamily: 'Poppins',

            fontSize: 12,

            height: 1.7,

            color: Colors.grey.shade800,
          ),

          textAlign: TextAlign.justify,
        ),

        if (showButton) ...[
          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,

            child: GestureDetector(
              onTap: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },

              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: const Color(0xFFFFC72C),

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  isExpanded ? 'Tutup' : 'Selengkapnya',

                  style: const TextStyle(
                    fontFamily: 'Poppins',

                    fontSize: 10,

                    fontWeight: FontWeight.w600,

                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// =======================================
/// PROGRESS NUMBER BOX
/// =======================================

class ProgressNumberBox extends StatelessWidget {
  final String number;
  final double progress;
  final bool isLast;

  const ProgressNumberBox({
    super.key,
    required this.number,
    required this.progress,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 72,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          /// GARIS BELAKANG
          if (!isLast)
            Positioned(
              top: 38,
              child: Container(
                width: 4,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

          /// GARIS PROGRESS
          if (!isLast)
            Positioned(
              top: 38,
              child: Container(
                width: 4,
                height: 34 * progress,
                decoration: BoxDecoration(
                  color: const Color(0xFF33D17A),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

          /// BOX ANGKA
          Positioned(
            top: 0,
            child: Stack(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A46C4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 38 * progress,
                    decoration: BoxDecoration(
                      color: const Color(0xFF33D17A),
                      borderRadius: progress >= 1
                          ? BorderRadius.circular(8)
                          : const BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  width: 38,
                  height: 38,
                  child: Center(
                    child: Text(
                      number,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
