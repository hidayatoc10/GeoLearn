class AiResponseModel {
  final String message;
  final List<Map<String, dynamic>> recommendations;

  AiResponseModel({
    required this.message,
    required this.recommendations,
  });
}