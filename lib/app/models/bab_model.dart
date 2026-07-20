class BabModel {

  final String id;

  final String title;

  final String description;

  final String coverImage;

  final int kelas;

  final int semester;

  final int order;

  final bool isPremium;

  BabModel({

    required this.id,

    required this.title,

    required this.description,

    required this.coverImage,

    required this.kelas,

    required this.semester,

    required this.order,

    required this.isPremium,
  });

  factory BabModel.fromMap(

    String id,

    Map<String, dynamic> map,

  ) {

    return BabModel(

      id: id,

      title:
          map["title"] ?? "",

      description:
          map["description"] ?? "",

      coverImage:
          map["coverImage"] ?? "",

      kelas:
          map["kelas"] ?? 0,

      semester:
          map["semester"] ?? 1,

      order:
          map["order"] ?? 0,

      isPremium:
          map["isPremium"] ?? false,
    );
  }

  Map<String, dynamic> toMap() {

    return {

      "title": title,

      "description": description,

      "coverImage": coverImage,

      "kelas": kelas,

      "semester": semester,

      "order": order,

      "isPremium": isPremium,
    };
  }
}