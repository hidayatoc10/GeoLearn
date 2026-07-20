import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/models/video_model.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:golearn/app/widgets/shimmer/video_shimmer.dart';
import 'package:provider/provider.dart';

import '../../app/viewmodels/video_viewmodel.dart';
import 'video_detail_view.dart';

class VideoView extends StatelessWidget {
  const VideoView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<VideoViewModel>(context);

    final filters = ["Semua", "Semester 1", "Semester 2"];

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),

          child: Column(
            children: [
              const SizedBox(height: 10),

              const Text(
                'Video Story Maps',

                style: TextStyle(
                  fontFamily: 'Poppins',

                  fontSize: 20,

                  fontWeight: FontWeight.w700,

                  color: Color(0xFF0A2A7A),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Pembelajaran interaktif dengan peta ArcGIS',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontFamily: 'Poppins',

                  fontSize: 11,

                  color: Color(0xFF6B7280),
                ),
              ),

              const SizedBox(height: 18),

              /// FILTER
              Row(
                children: List.generate(filters.length, (index) {
                  final isSelected = vm.selectedSemester == index;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index != 2 ? 8 : 0),

                      child: GestureDetector(
                        onTap: () {
                          vm.changeSemester(index);
                        },

                        child: Container(
                          height: 38,

                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF0047C7),
                                      Color(0xFF033287),
                                    ],
                                  )
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),

                          child: Center(
                            child: Text(
                              filters[index],

                              style: TextStyle(
                                fontFamily: 'Poppins',

                                fontSize: 11,

                                fontWeight: FontWeight.w600,

                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 18),

              /// REALTIME VIDEOS
              Expanded(
                child: StreamBuilder<List<VideoModel>>(
                  stream: vm.getVideosRealtime(),

                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const VideoShimmer();
                    }

                    final videos = snapshot.data!;

                    if (videos.isEmpty) {
                      return const Center(child: Text("Comming soon..."));
                    }

                    return ListView.separated(
                      itemCount: videos.length,

                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 14);
                      },

                      itemBuilder: (context, index) {
                        final item = videos[index];

                        return GestureDetector(
                          onTap: () async {
                            final isPremium = await PremiumService.isPremium();

                            if (item.isPremium && !isPremium) {
                              ToastService.showToast(
                                // ignore: deprecated_member_use, use_build_context_synchronously
                                context,
                                backgroundColor: Colors.red[900]!,
                                message:
                                    'Video ini hanya untuk pengguna premium. Silakan upgrade untuk mengaksesnya.',
                              );

                              return;
                            }

                            Navigator.push(
                              // ignore: deprecated_member_use, use_build_context_synchronously
                              context,

                              MaterialPageRoute(
                                builder: (_) => VideoDetailView(video: item),
                              ),
                            );
                          },

                          child: Container(
                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(14),

                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),

                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                /// THUMBNAIL
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),

                                      child: CachedNetworkImage(
                                        imageUrl: item.thumbnailUrl,

                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.28,
                                        height:
                                            MediaQuery.of(context).size.width *
                                            0.23,
                                        fit: BoxFit.cover,
                                      ),
                                    ),

                                    Positioned.fill(
                                      child: Center(
                                        child: Container(
                                          width: 38,

                                          height: 38,

                                          decoration: BoxDecoration(
                                            // ignore: deprecated_member_use, use_build_context_synchronously
                                            color: Colors.black.withOpacity(
                                              0.55,
                                            ),

                                            shape: BoxShape.circle,
                                          ),

                                          child: const Center(
                                            child: FaIcon(
                                              FontAwesomeIcons.play,

                                              size: 16,

                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 6,

                                      right: 6,

                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,

                                          vertical: 2,
                                        ),

                                        decoration: BoxDecoration(
                                          // ignore: deprecated_member_use, use_build_context_synchronously
                                          color: Colors.black.withOpacity(0.75),

                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),

                                        child: Text(
                                          item.duration,

                                          style: const TextStyle(
                                            fontFamily: 'Poppins',

                                            fontSize: 9,

                                            fontWeight: FontWeight.w500,

                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: SizedBox(
                                    height: 100,

                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          item.title,

                                          maxLines: 2,

                                          overflow: TextOverflow.ellipsis,

                                          style: const TextStyle(
                                            fontFamily: 'Poppins',

                                            fontSize: 13,

                                            fontWeight: FontWeight.w600,

                                            color: Color(0xFF1F2937),

                                            height: 1.4,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Row(
                                          children: [
                                            const FaIcon(
                                              FontAwesomeIcons.graduationCap,

                                              size: 11,

                                              color: Color(0xFF9CA3AF),
                                            ),

                                            const SizedBox(width: 4),

                                            Text(
                                              'Semester ${item.semester}',

                                              style: const TextStyle(
                                                fontFamily: 'Poppins',

                                                fontSize: 10,

                                                color: Color(0xFF9CA3AF),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const Spacer(),

                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [
                                            /// PROGRESS
                                            StreamBuilder<double>(
                                              stream: vm.getProgress(item.id),

                                              builder: (context, progressSnapshot) {
                                                final progress =
                                                    progressSnapshot.data ??
                                                    0.0;

                                                return ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(20),

                                                  child: LinearProgressIndicator(
                                                    value: progress,
                                                    minHeight:
                                                        MediaQuery.of(
                                                          context,
                                                        ).size.width *
                                                        0.012,

                                                    backgroundColor:
                                                        Colors.grey.shade200,

                                                    valueColor:
                                                        const AlwaysStoppedAnimation(
                                                          Color(0xFF22C55E),
                                                        ),
                                                  ),
                                                );
                                              },
                                            ),

                                            SizedBox(
                                              height:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.height *
                                                  0.008,
                                            ),

                                            /// STATUS
                                            Wrap(
                                              alignment: WrapAlignment.end,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.end,

                                              children: [
                                                if (item.isPremium) ...[
                                                  Icon(
                                                    Icons
                                                        .workspace_premium_rounded,

                                                    size:
                                                        MediaQuery.of(
                                                          context,
                                                        ).size.width *
                                                        0.032,

                                                    color: const Color(
                                                      0xFFFFB800,
                                                    ),
                                                  ),

                                                  SizedBox(
                                                    width:
                                                        MediaQuery.of(
                                                          context,
                                                        ).size.width *
                                                        0.01,
                                                  ),

                                                  Text(
                                                    'Premium',

                                                    overflow:
                                                        TextOverflow.ellipsis,

                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',

                                                      fontSize:
                                                          MediaQuery.of(
                                                            context,
                                                          ).size.width *
                                                          0.028,

                                                      fontWeight:
                                                          FontWeight.w600,

                                                      color: const Color(
                                                        0xFFFFB800,
                                                      ),
                                                    ),
                                                  ),
                                                ] else ...[
                                                  Text(
                                                    'Gratis',

                                                    overflow:
                                                        TextOverflow.ellipsis,

                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',

                                                      fontSize:
                                                          MediaQuery.of(
                                                            context,
                                                          ).size.width *
                                                          0.028,

                                                      fontWeight:
                                                          FontWeight.w600,

                                                      color: const Color(
                                                        0xFF22C55E,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
