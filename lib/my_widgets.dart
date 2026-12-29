import 'package:flutter/material.dart';

// custom widgets that are used in many pages

// a TextFormField that can't be empty
class MyTextField extends StatelessWidget {
  const MyTextField(
      {required this.controller,
      required this.hint,
      this.isPassword = false,
      this.isNumber = false,
      super.key});

  final TextEditingController controller;
  final String hint;
  final bool isPassword;
  final bool isNumber;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300.0,
      child: TextFormField(
        controller: controller,
        obscureText: isPassword, // replace typed text with * for passwords
        enableSuggestions: !isPassword,
        autocorrect: !isPassword,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
            border: const OutlineInputBorder(), labelText: hint),
        validator: (String? value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter ${hint.toLowerCase()}';
          }
          if (isNumber) {
            try {
              if (int.parse(value) < 1) {
                return 'Must be more than 0';
              }
            } catch (e) {
              return 'Please enter a number';
            }
          }
          return null; // null means the value is valid
        },
      ),
    );
  }
}

// a big button with an icon, used in the home page of each panel
class MenuButton extends StatelessWidget {
  const MenuButton(
      {required this.text,
      required this.icon,
      required this.color,
      required this.f,
      super.key});

  final String text;
  final IconData icon;
  final Color color;
  final Function() f;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const SizedBox(height: 15.0),
      SizedBox(
        width: 300.0,
        height: 70.0,
        child: ElevatedButton(
          onPressed: () {
            f();
          },
          child: Row(children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(width: 20.0),
            Text(text, style: const TextStyle(fontSize: 18.0)),
          ]),
        ),
      ),
    ]);
  }
}

// progress bar displayed when a page is loading data
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
        child: SizedBox(
            width: 100, height: 100, child: CircularProgressIndicator()));
  }
}

// displays a message at the bottom of the screen
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).clearSnackBars(); // remove the old message
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
