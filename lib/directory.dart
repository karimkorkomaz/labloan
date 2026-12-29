import 'package:flutter/material.dart';
import 'equipment.dart';
import 'my_widgets.dart';

// page that displays all the equipment for the admin
class Directory extends StatefulWidget {
  const Directory({super.key});

  @override
  State<Directory> createState() => _DirectoryState();
}

class _DirectoryState extends State<Directory> {
  bool _load = false; // used to show the equipment or the progress bar
  List<Equipment> _equipment = [];

  void update(bool success, String msg, List<Equipment> equipment) {
    if (!mounted) return;
    setState(() {
      _load = true;
      _equipment = equipment;
    });
    if (!success) {
      showMessage(context, msg);
    }
  }

  @override
  void initState() {
    super.initState();
    getEquipment(update, 'getEquipment.php', {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Directory'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: !_load
          ? const LoadingWidget()
          : ShowEquipment(
              equipment: _equipment,
              color: Colors.deepPurple.shade50,
              showWindows: true),
    );
  }
}
