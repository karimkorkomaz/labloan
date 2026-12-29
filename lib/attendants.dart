import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';
import 'my_widgets.dart';

// page that displays the attendants, and allows the admin to add an attendant
class Attendants extends StatefulWidget {
  const Attendants({super.key});

  @override
  State<Attendants> createState() => _AttendantsState();
}

class _AttendantsState extends State<Attendants> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerEmail = TextEditingController();
  bool _load = false; // used to show the attendants or the progress bar
  List<String> _attendants = [];

  @override
  void dispose() {
    _controllerEmail.dispose();
    super.dispose();
  }

  void update(bool success, String body) {
    if (!mounted) return;
    List<String> attendants = [];
    if (success) {
      for (var row in convert.jsonDecode(body)) {
        attendants.add(
            'Name: ${row['name']}\nEmail: ${row['email']}\nEquipment: ${row['items']}');
      }
    } else {
      showMessage(context, body);
    }
    setState(() {
      _load = true;
      _attendants = attendants;
    });
  }

  @override
  void initState() {
    super.initState();
    sendRequest(update, 'getAttendants.php', {});
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _load = false;
      });
      sendRequest((success, msg) {
        if (!mounted) return;
        showMessage(context, msg);
        if (success) {
          _controllerEmail.clear();
        }
        sendRequest(update, 'getAttendants.php', {}); // get the list again
      }, 'makeAttendant.php', {'email': _controllerEmail.text.trim()});
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendants'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: !_load
          ? const LoadingWidget()
          : Center(
              child: Column(children: [
                const SizedBox(height: 20.0),
                Form(
                    key: _formKey,
                    child: MyTextField(
                        controller: _controllerEmail,
                        hint: 'Email of a student account')),
                const SizedBox(height: 10.0),
                ElevatedButton(
                    onPressed: submit, child: const Text('Make attendant')),
                Flexible(
                  child: ListView.builder(
                    itemCount: _attendants.length,
                    itemBuilder: (context, index) => Column(children: [
                      const SizedBox(height: 10),
                      Container(
                        color: Colors.deepPurple.shade50,
                        padding: const EdgeInsets.all(10),
                        width: width * 0.9,
                        child: Text(_attendants[index],
                            style: const TextStyle(fontSize: 16.0)),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
    );
  }
}
