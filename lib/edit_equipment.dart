import 'package:flutter/material.dart';
import 'api.dart';
import 'date_time.dart';
import 'edit_window.dart';
import 'equipment.dart';
import 'my_widgets.dart';

// page that allows the attendant to change the units and windows of equipment
class EditEquipment extends StatefulWidget {
  const EditEquipment({required this.item, required this.update, super.key});

  final Equipment item;
  final Function() update; // callback function to refresh the equipment page

  @override
  State<EditEquipment> createState() => _EditEquipmentState();
}

class _EditEquipmentState extends State<EditEquipment> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerQuantity = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _controllerQuantity.text = widget.item.quantity;
  }

  @override
  void dispose() {
    _controllerQuantity.dispose();
    super.dispose();
  }

  // the API checks the loans, and refuses the change if there is a conflict
  void update(bool success, String msg) {
    if (!mounted) return;
    showMessage(context, msg);
    setState(() {
      _loading = false;
    });
    if (success) {
      widget.update(); // get the equipment again
      Navigator.of(context).pop();
    }
  }

  void saveQuantity() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      sendRequest(update, 'updateQuantity.php', {
        'eid': widget.item.eid,
        'quantity': _controllerQuantity.text.trim()
      });
    }
  }

  void deleteWindow(LoanWindow window) {
    setState(() {
      _loading = true;
    });
    sendRequest(update, 'deleteWindow.php',
        {'eid': widget.item.eid, 'wid': window.wid});
  }

  void openWindow(LoanWindow window) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => EditWindow(
            eid: widget.item.eid,
            window: window,
            update: (msg) {
              update(true, msg);
            })));
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Equipment'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Column(children: [
          const SizedBox(height: 20.0),
          Text(widget.item.name,
              style: const TextStyle(
                  fontSize: 25.0, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15.0),
          Form(
            key: _formKey,
            child: MyTextField(
                controller: _controllerQuantity,
                hint: 'Number of units',
                isNumber: true),
          ),
          const SizedBox(height: 10.0),
          ElevatedButton(
              onPressed: _loading ? null : saveQuantity,
              child: const Text('Save units')),
          const SizedBox(height: 20.0),
          const Text('Loan windows', style: TextStyle(fontSize: 20.0)),
          // convert the list of windows to a list of widgets
          Column(
              children: widget.item.windows.map<Widget>((LoanWindow window) {
            return Column(children: [
              const SizedBox(height: 10),
              Container(
                color: Colors.indigo.shade50,
                width: width * 0.9,
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  Flexible(
                      child: Text('From: ${window.start}\nTo: ${window.end}',
                          style: const TextStyle(fontSize: 16.0))),
                  IconButton(
                      onPressed: _loading
                          ? null
                          : () {
                              openWindow(window);
                            },
                      icon: const Icon(Icons.edit)),
                  IconButton(
                      onPressed: _loading
                          ? null
                          : () {
                              deleteWindow(window);
                            },
                      icon: const Icon(Icons.delete)),
                ]),
              ),
            ]);
          }).toList()),
          const SizedBox(height: 15.0),
          ElevatedButton(
              onPressed: _loading
                  ? null
                  : () {
                      // wid is 0 for a new window
                      openWindow(LoanWindow('0', hourText(0), hourText(24)));
                    },
              child: const Text('Add window')),
          const SizedBox(height: 15.0),
          Visibility(
              visible: _loading, child: const CircularProgressIndicator()),
        ]),
      ]),
    );
  }
}
