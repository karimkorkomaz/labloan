import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';
import 'my_widgets.dart';

// shows the loans that start or must be returned in the next hour.
// It is displayed in the home page of the student and the attendant
class ReminderWidget extends StatefulWidget {
  const ReminderWidget({super.key});

  @override
  State<ReminderWidget> createState() => _ReminderWidgetState();
}

class _ReminderWidgetState extends State<ReminderWidget> {
  List<String> _reminders = [];

  void update(bool success, String body) {
    if (!mounted || !success) return;
    List<String> reminders = [];
    for (var row in convert.jsonDecode(body)) {
      reminders.add(row);
      // display a message only when the reminder is new
      if (!_reminders.contains(row)) {
        showMessage(context, 'Reminder: $row');
      }
    }
    setState(() {
      _reminders = reminders;
    });
  }

  // checks for new reminders every minute, until the user logs out
  void checkReminders() async {
    while (mounted) {
      sendRequest(update, 'getReminders.php', {});
      await Future.delayed(const Duration(minutes: 1));
    }
  }

  @override
  void initState() {
    super.initState();
    checkReminders();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300.0,
      color: _reminders.isEmpty ? Colors.green.shade50 : Colors.orange.shade100,
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        Icon(_reminders.isEmpty
            ? Icons.notifications_none
            : Icons.notifications_active),
        const SizedBox(width: 10.0),
        Flexible(
            child: Text(
                _reminders.isEmpty
                    ? 'No reminders for the next hour'
                    : _reminders.join('\n'),
                style: const TextStyle(fontSize: 16.0))),
      ]),
    );
  }
}
