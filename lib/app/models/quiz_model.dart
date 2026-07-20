class QuizModel {
  final String id;
  final String title;
  final String description;
  final int duration;
  final int semester;
  final bool isPremium;
  final int totalQuestion;
  final String babId;

  QuizModel({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.semester,
    required this.isPremium,
    required this.totalQuestion,
    required this.babId,
  });

  factory QuizModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return QuizModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      duration: data['duration'] ?? 10,
      semester: data['semester'] ?? 1,
      isPremium: data['isPremium'] ?? false,
      totalQuestion: data['totalQuestion'] ?? 0,
      babId: data['babId'] ?? '',
    );
  }
}