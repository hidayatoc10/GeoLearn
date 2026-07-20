import 'package:cloud_firestore/cloud_firestore.dart';

class AiRecommendationService {
  static Future<List<Map<String, dynamic>>> getRecommendations({
    required String message,
  }) async {
    List<Map<String, dynamic>> recommendations = [];

    /// BAB
    final babSnapshot = await FirebaseFirestore.instance
        .collection('bab')
        .limit(2)
        .get();

    for (var doc in babSnapshot.docs) {
      final data = doc.data();

      recommendations.add({
        ...data,

        'id': doc.id,

        'type': 'bab',

        'image': data['coverImage'] ?? '',
      });
    }

    /// MATERI
    final materiSnapshot = await FirebaseFirestore.instance
        .collection('materi')
        .limit(2)
        .get();

    for (var doc in materiSnapshot.docs) {
      final data = doc.data();

      recommendations.add({
        ...data,

        'id': doc.id,

        'type': 'materi',

        'image': data['thumbnailUrl'] ?? '',
      });
    }

    /// SUB BAB
    final subBabSnapshot = await FirebaseFirestore.instance
        .collection('sub_bab')
        .limit(2)
        .get();

    for (var doc in subBabSnapshot.docs) {
      final data = doc.data();

      recommendations.add({
        ...data,

        'id': doc.id,

        'type': 'sub_bab',

        'image': data['thumbnail'] ?? '',
      });
    }

    /// VIDEO
    final videoSnapshot = await FirebaseFirestore.instance
        .collection('videos')
        .limit(2)
        .get();

    for (var doc in videoSnapshot.docs) {
      final data = doc.data();

      recommendations.add({
        ...data,

        'id': doc.id,

        'type': 'video',

        'image': data['arcgisImage'] ?? '',
      });
    }

    /// QUIZ
    final quizSnapshot = await FirebaseFirestore.instance
        .collection('quiz')
        .limit(2)
        .get();

    for (var doc in quizSnapshot.docs) {
      final data = doc.data();

      recommendations.add({
        ...data,

        'id': doc.id,

        'type': 'quiz',

        'image': data['thumbnail'] ?? '',
      });
    }

    return recommendations;
  }
}
