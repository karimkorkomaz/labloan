import 'package:flutter/material.dart';
import 'api.dart';
import 'date_time.dart';
import 'my_widgets.dart';
import 'option.dart';

// page that allows the attendant to add equipment
class AddEquipment extends StatefulWidget {
  const AddEquipment({super.key});

  @override
  State<AddEquipment> createState() => _AddEquipmentState();
}

class _AddEquipmentState extends State<AddEquipment> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerName = TextEditingController();
  final TextEditingController _controllerSpecs = TextEditingController();
  final TextEditingController _controllerBay = TextEditingController();
  final TextEditingController _controllerQuantity = TextEditingController();
  String _cid = categories.first.id;
  String _lid = labs.first.id;
  String _start = hourText(0);
  String _end = hourText(24 * 7); // one week
  bool _loading = false;

  @override
  void dispose() {
    _controllerName.dispose();
    _controllerSpecs.dispose();
    _controllerBay.dispose();
    _controllerQuantity.dispose();
    super.dispose();
  }

  void update(bool success, String msg) {
    if (!mounted) return;
    showMessage(context, msg);
    setState(() {
      _loading = false;
    });
    if (success) {
      Navigator.of(context).pop();
    }
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      sendRequest(update, 'addEquipment.php', {
        'name': _controllerName.text.trim(),
        'specs': _controllerSpecs.text.trim(),
        'bay': _controllerBay.text.trim(),
        'quantity': _controllerQuantity.text.trim(),
        'cid': _cid,
        'lid': _lid,
        'start': _start,
        'end': _end
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Equipment'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Form(
          key: _formKey,
          child: Column(children: [
            const SizedBox(height: 20.0),
            MyTextField(controller: _controllerName, hint: 'Name'),
            const SizedBox(height: 15.0),
            MyTextField(controller: _controllerSpecs, hint: 'Specifications'),
            const SizedBox(height: 15.0),
            MyDropdownMenuWidget(
                title: 'Category',
                options: categories,
                selected: _cid,
                update: (id) {
                  _cid = id;
                }),
            const SizedBox(height: 15.0),
            MyDropdownMenuWidget(
                title: 'Lab',
                options: labs,
                selected: _lid,
                update: (id) {
                  _lid = id;
                }),
            const SizedBox(height: 15.0),
            MyTextField(controller: _controllerBay, hint: 'Bay or locker'),
            const SizedBox(height: 15.0),
            MyTextField(
                controller: _controllerQuantity,
                hint: 'Number of units',
                isNumber: true),
            const SizedBox(height: 15.0),
            const Text('Students can borrow it between:',
                style: TextStyle(fontSize: 18.0)),
            const SizedBox(height: 15.0),
            DateTimeWidget(
                title: 'Start',
                selected: _start,
                update: (time) {
                  _start = time;
                }),
            const SizedBox(height: 15.0),
            DateTimeWidget(
                title: 'End',
                selected: _end,
                update: (time) {
                  _end = time;
                }),
            const SizedBox(height: 20.0),
            ElevatedButton(
                onPressed: _loading ? null : submit,
                child: const Text('Submit')),
            const SizedBox(height: 15.0),
            Visibility(
                visible: _loading, child: const CircularProgressIndicator()),
          ]),
        ),
      ]),
    );
  }
}
