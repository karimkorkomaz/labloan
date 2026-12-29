import 'package:flutter/material.dart';
import 'api.dart';
import 'attendants.dart';
import 'charts.dart';
import 'directory.dart';
import 'loan_history.dart';
import 'my_widgets.dart';

// main page of the admin panel
class AdminHome extends StatefulWidget {
  const AdminHome({required this.name, super.key});

  final String name; // name of the user

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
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
        title: const Text('Admin Panel'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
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
        MenuButton(
            text: 'Attendants',
            icon: Icons.people,
            color: Colors.deepPurple,
            f: () {
              openPage(const Attendants());
            }),
        MenuButton(
            text: 'Equipment directory',
            icon: Icons.inventory,
            color: Colors.deepPurple,
            f: () {
              openPage(const Directory());
            }),
        MenuButton(
            text: 'Loan history',
            icon: Icons.history,
            color: Colors.deepPurple,
            f: () {
              openPage(const LoanHistory());
            }),
        MenuButton(
            text: 'Usage charts',
            icon: Icons.bar_chart,
            color: Colors.deepPurple,
            f: () {
              openPage(const Charts());
            }),
      ]),
    );
  }
}
