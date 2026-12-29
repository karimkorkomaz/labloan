import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';

// class to represent a row from the availability_windows table
class LoanWindow {
  String wid;
  String start;
  String end;

  LoanWindow(this.wid, this.start, this.end);

  @override
  String toString() {
    return '$start to $end';
  }
}

// class to represent a row from the equipment table
// note: cid, lid and uid are replaced by names
class Equipment {
  String eid;
  String name;
  String specs;
  String bay;
  String quantity;
  String remaining; // units that are not used
  String category;
  String lab;
  String attendant;
  List<LoanWindow> windows;

  Equipment(this.eid, this.name, this.specs, this.bay, this.quantity,
      this.remaining, this.category, this.lab, this.attendant, this.windows);

  @override
  String toString() {
    return 'Category: $category\nLab: $lab, bay $bay\nAvailable units: $remaining of $quantity';
  }
}

// gets equipment from one of the API pages.
// The callback function receives the list, or an error message
void getEquipment(
    Function(bool success, String msg, List<Equipment> equipment) update,
    String page,
    Map<String, String> data) {
  sendRequest((success, body) {
    List<Equipment> equipment = [];
    if (success) {
      for (var row in convert.jsonDecode(body)) {
        List<LoanWindow> windows = [];
        for (var w in row['windows']) {
          windows.add(LoanWindow('${w['wid']}', w['start_time'], w['end_time']));
        }
        equipment.add(Equipment(
            '${row['eid']}',
            row['name'],
            row['specs'],
            row['bay'],
            '${row['quantity']}',
            '${row['remaining']}',
            row['category'],
            row['lab'],
            row['attendant'],
            windows));
      }
    }
    update(success, body, equipment);
  }, page, data);
}

// shows a list of equipment as a ListView
class ShowEquipment extends StatelessWidget {
  const ShowEquipment(
      {required this.equipment,
      required this.color,
      this.buttonText = '',
      this.showWindows = false,
      this.open,
      super.key});

  final List<Equipment> equipment;
  final Color color;
  final String buttonText; // there is no button if the text is empty
  final bool showWindows; // display the attendant and the windows
  final Function(Equipment)? open; // called when the button is pressed

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (equipment.isEmpty) {
      return const Center(
          child: Text('No equipment found', style: TextStyle(fontSize: 18.0)));
    }
    return ListView.builder(
      itemCount: equipment.length,
      itemBuilder: (context, index) => Column(children: [
        const SizedBox(height: 10),
        Container(
          color: color,
          padding: const EdgeInsets.all(10),
          width: width * 0.9,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(equipment[index].name,
                    style: const TextStyle(
                        fontSize: 20.0, fontWeight: FontWeight.bold)),
                Text(equipment[index].toString(),
                    style: const TextStyle(fontSize: 16.0)),
                Visibility(
                    visible: showWindows,
                    child: Text(
                        'Attendant: ${equipment[index].attendant}\n'
                        'Windows:\n${equipment[index].windows.join('\n')}',
                        style: const TextStyle(fontSize: 16.0))),
                Visibility(
                    visible: buttonText != '',
                    child: ElevatedButton(
                        onPressed: () {
                          open!(equipment[index]);
                        },
                        child: Text(buttonText))),
              ]),
        ),
      ]),
    );
  }
}
