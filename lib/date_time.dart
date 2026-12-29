import 'package:flutter/material.dart';
import 'option.dart';

// adds a zero to numbers less than 10, example: 9 becomes 09
String twoDigits(int number) {
  return number < 10 ? '0$number' : '$number';
}

// converts a date to text, example: 2026-12-29
String dateText(DateTime date) {
  return '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';
}

// returns the time after some hours from now, example: 2026-12-29 14:00
String hourText(int hours) {
  DateTime date = DateTime.now().add(Duration(hours: hours));
  return '${dateText(date)} ${twoDigits(date.hour)}:00';
}

// returns a list of days. first is the first day compared to today,
// example: -30 starts the list 30 days ago
List<Option> getDays(int first, int last) {
  List<Option> days = [];
  DateTime today = DateTime.now();
  for (int i = first; i <= last; i++) {
    // the constructor moves to the next month if the day is too big
    String day = dateText(DateTime(today.year, today.month, today.day + i));
    days.add(Option(day, i == 0 ? 'Today' : day));
  }
  return days;
}

// widget to select a day and an hour using 2 dropdowns
class DateTimeWidget extends StatefulWidget {
  const DateTimeWidget(
      {required this.title,
      required this.selected,
      required this.update,
      super.key});

  final String title;
  final String selected; // the first time to be displayed
  final Function(String) update; // callback function to return the time

  @override
  State<DateTimeWidget> createState() => _DateTimeWidgetState();
}

class _DateTimeWidgetState extends State<DateTimeWidget> {
  String _day = '';
  String _hour = '';
  List<Option> _days = [];
  final List<Option> _hours = [];

  @override
  void initState() {
    super.initState();
    // the time looks like 2026-12-29 14:00, split it to a day and an hour
    _day = widget.selected.split(' ')[0];
    _hour = widget.selected.split(' ')[1];
    _days = getDays(0, 60);
    // when we change an old window, its day may not be in the list
    bool found = false;
    for (var day in _days) {
      if (day.id == _day) {
        found = true;
      }
    }
    if (!found) {
      _days.add(Option(_day, _day));
    }
    for (int i = 0; i < 24; i++) {
      _hours.add(Option('${twoDigits(i)}:00', '${twoDigits(i)}:00'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      MyDropdownMenuWidget(
          title: '${widget.title} day',
          width: 170.0,
          options: _days,
          selected: _day,
          update: (day) {
            _day = day;
            widget.update('$_day $_hour');
          }),
      const SizedBox(width: 10.0),
      MyDropdownMenuWidget(
          title: 'Hour',
          width: 120.0,
          options: _hours,
          selected: _hour,
          update: (hour) {
            _hour = hour;
            widget.update('$_day $_hour');
          }),
    ]);
  }
}
