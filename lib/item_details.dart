import 'package:flutter/material.dart';
import 'api.dart';
import 'equipment.dart';
import 'my_widgets.dart';

// page that displays one item and allows the student to request a loan
class ItemDetails extends StatefulWidget {
  const ItemDetails(
      {required this.item, required this.start, required this.end, super.key});

  final Equipment item;
  final String start;
  final String end;

  @override
  State<ItemDetails> createState() => _ItemDetailsState();
}

class _ItemDetailsState extends State<ItemDetails> {
  bool _loading = false;

  void update(bool success, String msg) {
    if (!mounted) return;
    showMessage(context, msg);
    setState(() {
      _loading = false;
    });
    if (success) {
      Navigator.of(context).pop(); // close this page
      Navigator.of(context).pop(); // close the results, because they are old
    }
  }

  void submit() {
    setState(() {
      _loading = true;
    });
    sendRequest(update, 'requestLoan.php',
        {'eid': widget.item.eid, 'start': widget.start, 'end': widget.end});
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(children: [
        Column(children: [
          const SizedBox(height: 20.0),
          Text(widget.item.name,
              style: const TextStyle(
                  fontSize: 25.0, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15.0),
          Container(
            width: width * 0.9,
            color: Colors.teal.shade50,
            padding: const EdgeInsets.all(15),
            child: Text(
                '${widget.item}\nAttendant: ${widget.item.attendant}\n\n'
                'Specifications:\n${widget.item.specs}\n\n'
                'Pickup: ${widget.start}\nReturn: ${widget.end}',
                style: const TextStyle(fontSize: 18.0)),
          ),
          const SizedBox(height: 20.0),
          ElevatedButton(
              onPressed: _loading ? null : submit,
              child:
                  const Text('Request loan', style: TextStyle(fontSize: 18.0))),
          const SizedBox(height: 15.0),
          Visibility(
              visible: _loading, child: const CircularProgressIndicator()),
        ]),
      ]),
    );
  }
}
