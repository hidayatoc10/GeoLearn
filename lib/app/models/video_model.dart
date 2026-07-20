class VideoModel {

  final String id;

  final String babId;

  final String title;

  final String description;

  final String youtubeUrl;

  final String arcgisImage;

  final String duration;

  final int kelas;

  final int semester;

  final int order;

  final bool isPremium;

  VideoModel({

    required this.id,

    required this.babId,

    required this.title,

    required this.description,

    required this.youtubeUrl,

    required this.arcgisImage,

    required this.duration,

    required this.kelas,

    required this.semester,

    required this.order,

    required this.isPremium,
  });

  factory VideoModel.fromMap(

    String id,

    Map<String, dynamic> map,
  ) {

    return VideoModel(

      id: id,

      babId: map["babId"] ?? "",

      title: map["title"] ?? "",

      description:
          map["description"] ?? "",

      youtubeUrl:
          map["youtubeUrl"] ?? "",

      arcgisImage:
          map["arcgisImage"] ?? "",

      duration:
          map["duration"] ?? "",

      kelas: map["kelas"] ?? 10,

      semester:
          map["semester"] ?? 1,

      order: map["order"] ?? 0,

      isPremium:
          map["isPremium"] ?? false,
    );
  }

  /// AUTO THUMBNAIL
  String get thumbnailUrl {

    final uri =
        Uri.parse(youtubeUrl);

    final videoId =
        uri.queryParameters['v'];

    return
        'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
  }
}