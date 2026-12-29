import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'admin_home.dart';
import 'api.dart';
import 'attendant_home.dart';
import 'captcha.dart';
import 'my_widgets.dart';
import 'option.dart';
import 'register.dart';
import 'student_home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // the key is used to call the validators of the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  final TextEditingController _controllerCaptcha = TextEditingController();
  Captcha _captcha = Captcha('', '');
  bool _loading = true; // true while checking if the user is already logged in

  @override
  void dispose() {
    _controllerEmail.dispose();
    _controllerPassword.dispose();
    _controllerCaptcha.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    checkSavedData();
  }

  // opens the panel of the user, if he logged in during the last 24 hours
  void checkSavedData() {
    encryptedData.getString('token').then((String token) {
      if (token.isNotEmpty) {
        sendRequest((success, body) {
          if (success) {
            openPanel(body);
          } else {
            showLogin(body);
          }
        }, 'checkSession.php', {});
      } else {
        showLogin('');
      }
    });
  }

  // shows the login form with a new captcha, and a message if it is not empty
  void showLogin(String msg) {
    if (!mounted) return;
    if (msg != '') {
      showMessage(context, msg);
    }
    setState(() {
      _loading = false;
    });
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

  // opens the correct panel. user is a JSON object that has the name and role
  void openPanel(String user) {
    final row = convert.jsonDecode(user);
    // get the categories and labs first, because all the panels need them
    updateOptions((success, msg) {
      if (!mounted) return;
      if (!success) {
        showLogin(msg);
        return;
      }
      _controllerPassword.clear();
      Widget panel = StudentHome(name: row['name']);
      if (row['role'] == 'attendant') {
        panel = AttendantHome(name: row['name']);
      } else if (row['role'] == 'admin') {
        panel = AdminHome(name: row['name']);
      }
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (context) => panel))
          .then((value) {
        showLogin(''); // called when the user logs out
      });
    });
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      sendRequest((success, body) {
        if (success) {
          // save the token, so the user stays logged in for 24 hours
          final row = convert.jsonDecode(body);
          encryptedData.setString('token', row['token']).then((saved) {
            openPanel(body);
          });
        } else {
          showLogin(body);
        }
      }, 'login.php', {
        'email': _controllerEmail.text.trim(),
        'password': _controllerPassword.text,
        'captcha_id': _captcha.id,
        'captcha_answer': _controllerCaptcha.text.trim()
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Lab Loans'),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const LoadingWidget()
          : ListView(children: [
              Form(
                key: _formKey,
                child: Column(children: [
                  const SizedBox(height: 20.0),
                  const Icon(Icons.science, size: 80, color: Colors.blueGrey),
                  const SizedBox(height: 20.0),
                  MyTextField(controller: _controllerEmail, hint: 'Email'),
                  const SizedBox(height: 15.0),
                  MyTextField(
                      controller: _controllerPassword,
                      hint: 'Password',
                      isPassword: true),
                  const SizedBox(height: 15.0),
                  CaptchaWidget(
                      captcha: _captcha,
                      controller: _controllerCaptcha,
                      refresh: refreshCaptcha),
                  const SizedBox(height: 15.0),
                  ElevatedButton(
                      onPressed: submit,
                      child: const Text('Login',
                          style: TextStyle(fontSize: 18.0))),
                  const SizedBox(height: 15.0),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => const Register()));
                      },
                      child: const Text('Create a student account')),
                  const SizedBox(height: 20.0),
                ]),
              ),
            ]),
    );
  }
}
