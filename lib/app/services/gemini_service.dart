import 'dart:convert';

import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey = 'AIzaSyCQyICy1odjQ6gwpZlJLajHaR-4hgHXdBE';

  static Future<String> sendMessage({
    required String message,
    required String context,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
        ),

        headers: {'Content-Type': 'application/json'},

        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                      """
Kamu adalah AI pembelajaran geografi.

Gunakan data Firebase berikut untuk membantu user.

$context

Pertanyaan user:
$message

Jawab dengan gaya natural seperti ChatGPT.

Gunakan emoji agar lebih hidup 😊

Jangan terlalu formal.

Jawaban harus enak dibaca siswa SMA dan MUDAH DI PAHAMI.

Jangan selalu memberi rekomendasi materi jika user tidak meminta.
""",
                },
              ],
            },
          ],
        }),
      );

      final data = jsonDecode(response.body);

      return data['candidates'][0]['content']['parts'][0]['text'];
    } catch (e) {
      return 'Terjadi kesalahan';
    }
  }
}
