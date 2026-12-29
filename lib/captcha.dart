import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';

// class to represent a captcha question created by the API
class Captcha {
  String id;
  String question;

  Captcha(this.id, this.question);
}

// asks the API for a new captcha question
void getCaptcha(Function(Captcha captcha) update) {
  sendRequest((success, body) {
    if (success) {
      final row = convert.jsonDecode(body);
      update(Captcha(row['id'], row['question']));
    } else {
      update(Captcha('', '')); // no question, the user can press refresh
    }
  }, 'getCaptcha.php', {});
}

// shows the captcha question with a TextField for the answer
class CaptchaWidget extends StatelessWidget {
  const CaptchaWidget(
      {required this.captcha,
      required this.controller,
      required this.refresh,
      super.key});

  final Captcha captcha;
  final TextEditingController controller;
  final Function() refresh; // callback function to get another question

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300.0,
      color: Colors.blueGrey.shade50,
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
              captcha.question == ''
                  ? 'Press refresh'
                  : 'Captcha: ${captcha.question} = ?',
              style: const TextStyle(
                  fontSize: 18.0, fontWeight: FontWeight.bold)),
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
        ]),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              border: OutlineInputBorder(), hintText: 'Enter the answer'),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter the answer';
            }
            return null;
          },
        ),
      ]),
    );
  }
}
