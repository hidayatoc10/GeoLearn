import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:golearn/app/models/video_model.dart';
import 'package:golearn/app/services/premium_service.dart';
import 'package:golearn/app/services/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../app/viewmodels/video_viewmodel.dart';

class VideoDetailView extends StatefulWidget {
  final VideoModel video;

  const VideoDetailView({super.key, required this.video});

  @override
  State<VideoDetailView> createState() => _VideoDetailViewState();
}

class _VideoDetailViewState extends State<VideoDetailView> {
  late YoutubePlayerController _controller;

  bool showFullDescription = false;
  @override
  void initState() {
    super.initState();

    final videoId = YoutubePlayer.convertUrlToId(widget.video.youtubeUrl);

    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? "",

      flags: const YoutubePlayerFlags(
        autoPlay: false,

        mute: false,

        enableCaption: false,
      ),
    );

    /// FULLSCREEN LISTENER
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    /// SAVE PROGRESS
    bool xpAdded = false;
    bool showFullDescription = false;
    _controller.addListener(() async {
      if (!mounted) return;

      final total = _controller.metadata.duration.inSeconds;

      final current = _controller.value.position.inSeconds;

      /// SAVE PROGRESS
      if (total > 0) {
        final progress = current / total;

        await Provider.of<VideoViewModel>(context, listen: false).saveProgress(
          videoId: widget.video.id,

          progress: progress,

          position: current,
        );
      }

      /// =====================
      /// VIDEO SELESAI
      /// =====================

      if (_controller.value.playerState == PlayerState.ended && !xpAdded) {
        xpAdded = true;

        await Provider.of<VideoViewModel>(
          context,
          listen: false,
        ).completeVideo(videoId: widget.video.id);
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<VideoViewModel>(context);

    final description = widget.video.description;

    final isLong = description.length > 170;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: _controller.value.isFullScreen
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,

              elevation: 0,

              centerTitle: true,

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

              title: const Text(
                'Video Story Maps',

                style: TextStyle(
                  fontFamily: 'Poppins',

                  fontSize: 16,

                  fontWeight: FontWeight.w600,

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

      body: YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _controller,

          showVideoProgressIndicator: true,

          progressIndicatorColor: const Color(0xFF0A2A7A),

          onReady: () async {
            final doc = await FirebaseFirestore.instance
                .collection("user_progress")
                .doc(FirebaseAuth.instance.currentUser!.uid)
                .collection("video_progress")
                .doc(widget.video.id)
                .get();

            if (doc.exists) {
              final position = doc.data()?["position"] ?? 0;

              if (position > 0) {
                _controller.seekTo(Duration(seconds: position));
              }
            }

            _controller.addListener(() {
              if (_controller.value.isFullScreen) {
                SystemChrome.setEnabledSystemUIMode(
                  SystemUiMode.immersiveSticky,
                );
              } else {
                SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
              }
            });
          },
        ),

        builder: (context, player) {
          return StreamBuilder<List<VideoModel>>(
            stream: vm.getVideosRealtime(),

            builder: (context, snapshot) {
              final videos = snapshot.data ?? [];

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),

                children: [
                  const SizedBox(height: 10),

                  /// TITLE
                  Text(
                    widget.video.title,

                    style: const TextStyle(
                      fontFamily: 'Poppins',

                      fontSize: 13,

                      fontWeight: FontWeight.w700,

                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// PLAYER
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),

                    child: player,
                  ),

                  const SizedBox(height: 16),

                  /// DESCRIPTION
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        showFullDescription
                            ? description
                            : isLong
                            ? '${description.substring(0, 170)}...'
                            : description,

                        textAlign: TextAlign.justify,

                        style: TextStyle(
                          fontFamily: 'Poppins',

                          fontSize: 11,

                          height: 1.8,

                          color: Colors.grey.shade700,
                        ),
                      ),

                      if (isLong)
                        Align(
                          alignment: Alignment.centerRight,

                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                showFullDescription = !showFullDescription;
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
                                showFullDescription ? 'Tutup' : 'Selengkapnya',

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
                  ),

                  const SizedBox(height: 22),

                  /// HASIL ARC GIS
                  if (widget.video.arcgisImage.isNotEmpty) ...[
                    const Text(
                      'Hasil Arcgis',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A2A7A),
                      ),
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),

                      child: CachedNetworkImage(
                        imageUrl: widget.video.arcgisImage,

                        width: double.infinity,

                        height: 230,

                        fit: BoxFit.cover,

                        placeholder: (context, url) {
                          return Shimmer(
                            duration: const Duration(seconds: 2),
                            child: Container(
                              width: double.infinity,
                              height: 230,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],

                  /// VIDEO LAINNYA
                  const Text(
                    'Video Lainnya',

                    style: TextStyle(
                      fontFamily: 'Poppins',

                      fontSize: 13,

                      fontWeight: FontWeight.w700,

                      color: Color(0xFF0A2A7A),
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    height: 170,

                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,

                      itemCount: videos.length,

                      separatorBuilder: (context, index) {
                        return const SizedBox(width: 12);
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

                            Navigator.pushReplacement(
                              // ignore: deprecated_member_use, use_build_context_synchronously
                              context,

                              MaterialPageRoute(
                                builder: (_) => VideoDetailView(video: item),
                              ),
                            );
                          },

                          child: SizedBox(
                            width: 140,

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),

                                      child: CachedNetworkImage(
                                        imageUrl: item.thumbnailUrl,

                                        width: 140,

                                        height: 95,

                                        fit: BoxFit.cover,

                                        placeholder: (context, url) {
                                          return Shimmer(
                                            duration: const Duration(
                                              seconds: 2,
                                            ),

                                            child: Container(
                                              width: 140,
                                              height: 95,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),

                                    Positioned.fill(
                                      child: Center(
                                        child: Container(
                                          width: 34,

                                          height: 34,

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

                                              size: 14,

                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    /// PREMIUM
                                    if (item.isPremium)
                                      Positioned(
                                        top: 8,

                                        left: 8,

                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,

                                            vertical: 4,
                                          ),

                                          decoration: BoxDecoration(
                                            color: Colors.white,

                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),

                                          child: const Text(
                                            'Premium',

                                            style: TextStyle(
                                              fontFamily: 'Poppins',

                                              fontSize: 10,

                                              fontWeight: FontWeight.w600,

                                              color: Color(0xFFFF9800),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  item.title,

                                  maxLines: 2,

                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    fontFamily: 'Poppins',

                                    fontSize: 10,

                                    fontWeight: FontWeight.w500,

                                    color: Color(0xFF374151),

                                    height: 1.5,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  'Semester ${item.semester}',

                                  style: const TextStyle(
                                    fontFamily: 'Poppins',

                                    fontSize: 9,

                                    color: Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
