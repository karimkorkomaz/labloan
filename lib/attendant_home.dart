import 'package:flutter/material.dart';
import 'api.dart';
import 'add_equipment.dart';
import 'attendant_loans.dart';
import 'my_equipment.dart';
import 'my_widgets.dart';
import 'reminder.dart';

// main page of the lab attendant panel
class AttendantHome extends StatefulWidget {
  const AttendantHome({required this.name, super.key});

  final String name; // name of the user

  @override
  State<AttendantHome> createState() => _AttendantHomeState();
}

class _AttendantHomeState extends State<AttendantHome> {
  void openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              onPressed: () {
                logout(() {
                  if (!mounted) return;
                  Navigator.of(context).pop(); // go back to the login page
                });
              },
              icon: const Icon(Icons.logout))
        ],
        title: const Text('Attendant Panel'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        // the below line disables the back button on the AppBar
        automaticallyImplyLeading: false,
      ),
      body: ListView(children: [
        const SizedBox(height: 20.0),
        Center(
            child: Text('Welcome ${widget.name}',
                style: const TextStyle(
                    fontSize: 22.0, fontWeight: FontWeight.bold))),
        const SizedBox(height: 15.0),
        const Center(child: ReminderWidget()),
        MenuButton(
            text: 'My equipment',
            icon: Icons.inventory,
            color: Colors.indigo,
            f: () {
              openPage(const MyEquipment());
            }),
        MenuButton(
            text: 'Add equipment',
            icon: Icons.add_box,
            color: Colors.indigo,
            f: () {
              openPage(const AddEquipment());
            }),
        MenuButton(
            text: 'Student loans',
            icon: Icons.assignment,
            color: Colors.indigo,
            f: () {
              openPage(const AttendantLoans());
            }),
      ]),
    );
  }
}
