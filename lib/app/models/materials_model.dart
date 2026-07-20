class MaterialModel {

  final String id;

  final String babId;

  final String title;

  final String description;

  final String thumbnailUrl;

  final String pdfUrl;

  final int order;

  final bool isPremium;

  MaterialModel({

    required this.id,

    required this.babId,

    required this.title,

    required this.description,

    required this.thumbnailUrl,

    required this.pdfUrl,

    required this.order,

    required this.isPremium,
  });

  factory MaterialModel.fromMap(

    String id,

    Map<String, dynamic> map,

  ) {

    return MaterialModel(

      id: id,

      babId:
          map["babId"] ?? "",

      title:
          map["title"] ?? "",

      description:
          map["description"] ?? "",

      thumbnailUrl:
          map["thumbnailUrl"] ?? "",

      pdfUrl:
          map["pdfUrl"] ?? "",

      order:
          map["order"] ?? 0,

      isPremium:
          map["isPremium"] ?? false,
    );
  }

  Map<String, dynamic> toMap() {

    return {

      "babId": babId,

      "title": title,

      "description": description,

      "thumbnailUrl": thumbnailUrl,

      "pdfUrl": pdfUrl,

      "order": order,

      "isPremium": isPremium,
    };
  }
}