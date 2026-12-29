import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';

// class to represent one choice in a dropdown, for example a category or a lab
class Option {
  String id;
  String name;

  Option(this.id, this.name);

  @override
  String toString() {
    return name;
  }
}

// lists retrieved from the database, used to populate the dropdowns
List<Option> categories = [];
List<Option> labs = [];

// asynchronously update the categories and labs lists
void updateOptions(Function(bool success, String msg) update) {
  sendRequest((success, body) {
    if (success) {
      final jsonResponse = convert.jsonDecode(body);
      categories.clear();
      for (var row in jsonResponse['categories']) {
        categories.add(Option('${row['id']}', row['name']));
      }
      labs.clear();
      for (var row in jsonResponse['labs']) {
        labs.add(Option('${row['id']}', row['name']));
      }
    }
    update(success, body);
  }, 'getOptions.php', {});
}

// returns a new list that starts with an option to select everything
List<Option> withAll(String name, List<Option> options) {
  List<Option> result = [Option('', name)];
  result.addAll(options);
  return result;
}

// dropdown that is populated using a list of options
class MyDropdownMenuWidget extends StatefulWidget {
  const MyDropdownMenuWidget(
      {required this.title,
      required this.options,
      required this.selected,
      required this.update,
      this.width = 300.0,
      super.key});

  final String title;
  final List<Option> options;
  final String selected; // id of the first option to be displayed
  final double width;
  final Function(String) update; // callback function to return the selected id

  @override
  State<MyDropdownMenuWidget> createState() => _MyDropdownMenuWidgetState();
}

class _MyDropdownMenuWidgetState extends State<MyDropdownMenuWidget> {
  @override
  Widget build(BuildContext context) {
    return DropdownMenu(
        width: widget.width,
        menuHeight: 300.0,
        requestFocusOnTap: false, // the user can only select, not type
        label: Text(widget.title),
        initialSelection: widget.selected,
        onSelected: (id) {
          setState(() {
            widget.update(id as String);
          });
        },
        // convert the list of options to a list of DropdownMenuEntries
        dropdownMenuEntries:
            widget.options.map<DropdownMenuEntry<String>>((Option option) {
          return DropdownMenuEntry(value: option.id, label: option.toString());
        }).toList());
  }
}
