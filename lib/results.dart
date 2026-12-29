import 'package:flutter/material.dart';
import 'equipment.dart';
import 'item_details.dart';

// page that displays the equipment that match the search
class Results extends StatelessWidget {
  const Results(
      {required this.equipment,
      required this.start,
      required this.end,
      super.key});

  final List<Equipment> equipment;
  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Equipment'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ShowEquipment(
          equipment: equipment,
          color: Colors.teal.shade50,
          buttonText: 'Details',
          open: (item) {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) =>
                    ItemDetails(item: item, start: start, end: end)));
          }),
    );
  }
}
