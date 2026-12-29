import 'package:flutter/material.dart';
import 'api.dart';
import 'my_loans.dart';
import 'my_widgets.dart';
import 'reminder.dart';
import 'search.dart';

// main page of the student panel
class StudentHome extends StatefulWidget {
  const StudentHome({required this.name, super.key});

  final String name; // name of the user

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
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
        title: const Text('Student Panel'),
        centerTitle: true,
        backgroundColor: Colors.teal,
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
            text: 'Search equipment',
            icon: Icons.search,
            color: Colors.teal,
            f: () {
              openPage(const Search());
            }),
        MenuButton(
            text: 'My loans',
            icon: Icons.assignment,
            color: Colors.teal,
            f: () {
              openPage(const MyLoans());
            }),
      ]),
    );
  }
}
