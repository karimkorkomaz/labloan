import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';
import 'my_widgets.dart';

// class to represent one bar in a chart
class Bar {
  String name;
  int total;

  Bar(this.name, this.total);
}

// draws a bar chart using containers. The width depends on the total
class BarChart extends StatelessWidget {
  const BarChart(
      {required this.title, required this.bars, required this.color, super.key});

  final String title;
  final List<Bar> bars; // the first bar has the biggest total
  final Color color;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Column(children: [
      const SizedBox(height: 20.0),
      Text(title,
          style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10.0),
      Visibility(
          visible: bars.isEmpty,
          child: const Text('No loans yet', style: TextStyle(fontSize: 18.0))),
      Column(
          children: bars.map<Widget>((Bar bar) {
        return SizedBox(
          width: width * 0.9,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bar.name, style: const TextStyle(fontSize: 16.0)),
            Row(children: [
              Container(
                  width: width * 0.75 * bar.total / bars.first.total,
                  height: 25.0,
                  color: color),
              const SizedBox(width: 10.0),
              Text('${bar.total}', style: const TextStyle(fontSize: 16.0)),
            ]),
            const SizedBox(height: 10.0),
          ]),
        );
      }).toList()),
    ]);
  }
}

// page that displays the top borrowers and top items
class Charts extends StatefulWidget {
  const Charts({super.key});

  @override
  State<Charts> createState() => _ChartsState();
}

class _ChartsState extends State<Charts> {
  bool _load = false; // used to show the charts or the progress bar
  final List<Bar> _students = [];
  final List<Bar> _items = [];

  void update(bool success, String body) {
    if (!mounted) return;
    if (success) {
      final jsonResponse = convert.jsonDecode(body);
      for (var row in jsonResponse['students']) {
        _students.add(Bar(row['name'], int.parse('${row['total']}')));
      }
      for (var row in jsonResponse['items']) {
        _items.add(Bar(row['name'], int.parse('${row['total']}')));
      }
    } else {
      showMessage(context, body);
    }
    setState(() {
      _load = true;
    });
  }

  @override
  void initState() {
    super.initState();
    sendRequest(update, 'getCharts.php', {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usage Charts'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: !_load
          ? const LoadingWidget()
          : ListView(children: [
              BarChart(
                  title: 'Top borrowers', bars: _students, color: Colors.teal),
              BarChart(
                  title: 'Most requested equipment',
                  bars: _items,
                  color: Colors.deepPurple),
            ]),
    );
  }
}
