import 'package:flutter/material.dart';
import 'api.dart';
import 'my_widgets.dart';

// second step of creating an account: the user enters the code from the email
class CreateAccount extends StatefulWidget {
  const CreateAccount({required this.email, super.key});

  final String email;

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerCode = TextEditingController();
  final TextEditingController _controllerName = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _controllerCode.dispose();
    _controllerName.dispose();
    _controllerPassword.dispose();
    super.dispose();
  }

  void update(bool success, String msg) {
    if (!mounted) return;
    showMessage(context, msg);
    setState(() {
      _loading = false;
    });
    if (success) {
      Navigator.of(context).pop(); // close this page
      Navigator.of(context).pop(); // close the verify email page
    }
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      sendRequest(update, 'register.php', {
        'email': widget.email,
        'code': _controllerCode.text.trim(),
        'name': _controllerName.text.trim(),
        'password': _controllerPassword.text
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Form(
          key: _formKey,
          child: Column(children: [
            const SizedBox(height: 20.0),
            SizedBox(
                width: 300.0,
                child: Text('Code sent to ${widget.email}',
                    style: const TextStyle(fontSize: 18.0))),
            const SizedBox(height: 15.0),
            MyTextField(
                controller: _controllerCode,
                hint: 'Code from email',
                isNumber: true),
            const SizedBox(height: 15.0),
            MyTextField(controller: _controllerName, hint: 'Full name'),
            const SizedBox(height: 15.0),
            MyTextField(
                controller: _controllerPassword,
                hint: 'Password',
                isPassword: true),
            const SizedBox(height: 15.0),
            ElevatedButton(
                onPressed: _loading ? null : submit,
                child: const Text('Create account')),
            const SizedBox(height: 15.0),
            Visibility(
                visible: _loading, child: const CircularProgressIndicator()),
          ]),
        ),
      ]),
    );
  }
}
