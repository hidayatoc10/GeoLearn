class QuestionModel {
  final String id;
  final String question;
  final List answers;
  final int correctAnswer;
  final String explanation;
  final int order;

  QuestionModel({
    required this.id,
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.explanation,
    required this.order,
  });

  factory QuestionModel.fromFirestore(String id, Map<String, dynamic> data) {
    return QuestionModel(
      id: id,
      question: data['question'] ?? '',
      answers: data['answers'] ?? [],
      correctAnswer: data['correctAnswer'] ?? 0,
      explanation: data['explanation'] ?? '',
      order: data['order'] ?? 0,
    );
  }
}
