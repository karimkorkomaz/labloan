import 'package:flutter/material.dart';
import 'api.dart';
import 'date_time.dart';
import 'equipment.dart';
import 'my_widgets.dart';

// page that allows the attendant to add or change a loan window
class EditWindow extends StatefulWidget {
  const EditWindow(
      {required this.eid,
      required this.window,
      required this.update,
      super.key});

  final String eid;
  final LoanWindow window;
  final Function(String msg) update; // called after the window is saved

  @override
  State<EditWindow> createState() => _EditWindowState();
}

class _EditWindowState extends State<EditWindow> {
  String _start = '';
  String _end = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _start = widget.window.start;
    _end = widget.window.end;
  }

  void update(bool success, String msg) {
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
    if (success) {
      Navigator.of(context).pop(); // close this page
      widget.update(msg); // then the edit page shows the message and closes
    } else {
      showMessage(context, msg);
    }
  }

  void submit() {
    setState(() {
      _loading = true;
    });
    sendRequest(update, 'saveWindow.php', {
      'eid': widget.eid,
      'wid': widget.window.wid,
      'start': _start,
      'end': _end
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan Window'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Column(children: [
          const SizedBox(height: 20.0),
          DateTimeWidget(
              title: 'Start',
              selected: _start,
              update: (time) {
                _start = time;
              }),
          const SizedBox(height: 15.0),
          DateTimeWidget(
              title: 'End',
              selected: _end,
              update: (time) {
                _end = time;
              }),
          const SizedBox(height: 20.0),
          ElevatedButton(
              onPressed: _loading ? null : submit, child: const Text('Save')),
          const SizedBox(height: 15.0),
          Visibility(
              visible: _loading, child: const CircularProgressIndicator()),
        ]),
      ]),
    );
  }
}
