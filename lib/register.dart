import 'package:flutter/material.dart';
import 'api.dart';
import 'captcha.dart';
import 'create_account.dart';
import 'my_widgets.dart';

// first step of creating an account: send a code to the email of the user
class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerCaptcha = TextEditingController();
  Captcha _captcha = Captcha('', '');
  bool _loading = false;

  @override
  void dispose() {
    _controllerEmail.dispose();
    _controllerCaptcha.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    refreshCaptcha();
  }

  void refreshCaptcha() {
    _controllerCaptcha.clear();
    setState(() {
      _captcha = Captcha('', ''); // remove the old question
    });
    getCaptcha((captcha) {
      if (!mounted) return;
      setState(() {
        _captcha = captcha;
      });
    });
  }

  // called after the API answers
  void update(bool success, String msg) {
    if (!mounted) return;
    showMessage(context, msg);
    setState(() {
      _loading = false;
    });
    refreshCaptcha(); // a captcha can only be used once
    if (success) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) =>
              CreateAccount(email: _controllerEmail.text.trim())));
    }
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      sendRequest(update, 'sendCode.php', {
        'email': _controllerEmail.text.trim(),
        'captcha_id': _captcha.id,
        'captcha_answer': _controllerCaptcha.text.trim()
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Form(
          key: _formKey,
          child: Column(children: [
            const SizedBox(height: 20.0),
            const SizedBox(
                width: 300.0,
                child: Text('We will send a code to your email address',
                    style: TextStyle(fontSize: 18.0))),
            const SizedBox(height: 15.0),
            MyTextField(controller: _controllerEmail, hint: 'Email'),
            const SizedBox(height: 15.0),
            CaptchaWidget(
                captcha: _captcha,
                controller: _controllerCaptcha,
                refresh: refreshCaptcha),
            const SizedBox(height: 15.0),
            ElevatedButton(
                onPressed: _loading ? null : submit,
                child: const Text('Send code')),
            const SizedBox(height: 15.0),
            Visibility(
                visible: _loading, child: const CircularProgressIndicator()),
          ]),
        ),
      ]),
    );
  }
}
