import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> getSchoolName(String npsn) async {
  try {
    final response = await http.get(
      Uri.parse('https://api-sekolah-indonesia.vercel.app/sekolah?npsn=$npsn'),
    );

    final json = jsonDecode(response.body);

    if (json['dataSekolah'] != null && json['dataSekolah'].isNotEmpty) {
      return json['dataSekolah'][0]['sekolah'];
    }

    return '-';
  } catch (e) {
    return '-';
  }
}

Future<bool> isValidNpsn(String npsn) async {
  try {
    final response = await http.get(
      Uri.parse('https://api-sekolah-indonesia.vercel.app/sekolah?npsn=$npsn'),
    );

    if (response.statusCode != 200) {
      return false;
    }

    final json = jsonDecode(response.body);

    return json['dataSekolah'] != null && json['dataSekolah'].isNotEmpty;
  } catch (e) {
    return false;
  }
}
