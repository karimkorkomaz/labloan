import 'package:flutter/material.dart';
import 'edit_equipment.dart';
import 'equipment.dart';
import 'my_widgets.dart';

// page that displays the equipment managed by the attendant
class MyEquipment extends StatefulWidget {
  const MyEquipment({super.key});

  @override
  State<MyEquipment> createState() => _MyEquipmentState();
}

class _MyEquipmentState extends State<MyEquipment> {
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

  void refresh() {
    setState(() {
      _load = false;
    });
    getEquipment(update, 'getEquipment.php', {});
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
        actions: [
          IconButton(
              onPressed: _load ? refresh : null,
              icon: const Icon(Icons.refresh))
        ],
        title: const Text('My Equipment'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: !_load
          ? const LoadingWidget()
          : ShowEquipment(
              equipment: _equipment,
              color: Colors.indigo.shade50,
              buttonText: 'Edit',
              open: (item) {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        EditEquipment(item: item, update: refresh)));
              }),
    );
  }
}
