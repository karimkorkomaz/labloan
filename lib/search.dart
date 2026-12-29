import 'package:flutter/material.dart';
import 'date_time.dart';
import 'equipment.dart';
import 'my_widgets.dart';
import 'option.dart';
import 'results.dart';

// page that allows the student to select what he needs and when he needs it
class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  String _cid = ''; // empty means all categories
  String _lid = ''; // empty means all labs
  String _start = hourText(1);
  String _end = hourText(2);
  bool _loading = false;

  void update(bool success, String msg, List<Equipment> equipment) {
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
    if (success) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) =>
              Results(equipment: equipment, start: _start, end: _end)));
    } else {
      showMessage(context, msg);
    }
  }

  void submit() {
    setState(() {
      _loading = true;
    });
    getEquipment(update, 'searchEquipment.php',
        {'cid': _cid, 'lid': _lid, 'start': _start, 'end': _end});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Equipment'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Column(children: [
          const SizedBox(height: 20.0),
          MyDropdownMenuWidget(
              title: 'Category',
              options: withAll('All categories', categories),
              selected: _cid,
              update: (id) {
                _cid = id;
              }),
          const SizedBox(height: 15.0),
          MyDropdownMenuWidget(
              title: 'Lab',
              options: withAll('All labs', labs),
              selected: _lid,
              update: (id) {
                _lid = id;
              }),
          const SizedBox(height: 15.0),
          DateTimeWidget(
              title: 'Pickup',
              selected: _start,
              update: (time) {
                _start = time;
              }),
          const SizedBox(height: 15.0),
          DateTimeWidget(
              title: 'Return',
              selected: _end,
              update: (time) {
                _end = time;
              }),
          const SizedBox(height: 20.0),
          ElevatedButton(
              onPressed: _loading ? null : submit,
              child: const Text('Search', style: TextStyle(fontSize: 18.0))),
          const SizedBox(height: 15.0),
          Visibility(
              visible: _loading, child: const CircularProgressIndicator()),
        ]),
      ]),
    );
  }
}
