import 'dart:convert' as convert;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:http/http.dart' as http;

// domain of the server
const String baseURL = 'https://labloan.wasmer.app';
// used to store the token of the user after login
EncryptedSharedPreferences encryptedData = EncryptedSharedPreferences();

// sends a JSON object to one of the API pages using http post.
// The update function is called with the answer when the request is completed
void sendRequest(Function(bool success, String body) update, String page,
    Map<String, String> data) async {
  bool success = false;
  String body = 'connection error';
  try {
    // the token tells the API which user is logged in
    data['token'] = await encryptedData.getString('token');
    final response = await http
        .post(Uri.parse('$baseURL/$page'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: convert.jsonEncode(data))
        .timeout(const Duration(seconds: 20));
    success = response.statusCode == 200;
    body = response.body;
  } catch (e) {
    success = false;
  }
  update(success, body);
}

// ends the session on the server and removes the token from the phone
void logout(Function() update) {
  sendRequest((success, body) {
    encryptedData.remove('token').then((removed) {
      update();
    });
  }, 'logout.php', {});
}
