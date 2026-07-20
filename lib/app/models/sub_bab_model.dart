class SubBabModel {

  final String id;
  final String babId;
  final String title;
  final int order;
  final bool isPremium;

  SubBabModel({
    required this.id,
    required this.babId,
    required this.title,
    required this.order,
    required this.isPremium,
  });

  factory SubBabModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {

    return SubBabModel(
      id: id,
      babId: map["babId"],
      title: map["title"],
      order: map["order"],
      isPremium: map["isPremium"],
    );
  }
}