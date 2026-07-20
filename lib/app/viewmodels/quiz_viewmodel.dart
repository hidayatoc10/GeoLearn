import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:golearn/app/models/question_model.dart';
import 'package:golearn/app/models/quiz_model.dart';

class QuizViewModel extends ChangeNotifier {

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  List<QuizModel> quizzes = [];

  List<QuestionModel> questions = [];

  bool isLoading = false;

  Future<void> getQuiz() async {

    isLoading = true;
    notifyListeners();

    final snapshot = await _firestore
        .collection('quiz')
        .orderBy('semester')
        .get();

    quizzes = snapshot.docs
        .map(
          (e) => QuizModel.fromFirestore(
            e.id,
            e.data(),
          ),
        )
        .toList();

    isLoading = false;
    notifyListeners();
  }

  Future<void> getQuestions(
    String quizId,
  ) async {

    final snapshot = await _firestore
        .collection('quiz')
        .doc(quizId)
        .collection('questions')
        .orderBy('order')
        .get();

    questions = snapshot.docs
        .map(
          (e) => QuestionModel.fromFirestore(
            e.id,
            e.data(),
          ),
        )
        .toList();

    notifyListeners();
  }
}