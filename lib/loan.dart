import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'api.dart';
import 'option.dart';

// class to represent a row from the loans table
class Loan {
  String loanId;
  String item;
  String category;
  String lab;
  String bay;
  String student;
  String email;
  String start;
  String end;
  String status; // reserved, missed, active, late, returned or cancelled

  Loan(this.loanId, this.item, this.category, this.lab, this.bay, this.student,
      this.email, this.start, this.end, this.status);

  @override
  String toString() {
    return 'Category: $category\nLab: $lab, bay $bay\nFrom: $start\nTo: $end\nStatus: $status';
  }
}

// the groups of loans that the user can select
List<Option> loanGroups = [
  Option('', 'All loans'),
  Option('upcoming', 'Upcoming'),
  Option('active', 'Active'),
  Option('past', 'Past')
];

// gets the loans of the user. The callback receives the list, or an error message
void getLoans(Function(bool success, String msg, List<Loan> loans) update,
    Map<String, String> data) {
  sendRequest((success, body) {
    List<Loan> loans = [];
    if (success) {
      for (var row in convert.jsonDecode(body)) {
        loans.add(Loan(
            '${row['loan_id']}',
            row['item'],
            row['category'],
            row['lab'],
            row['bay'],
            row['student'],
            row['email'],
            row['start_time'],
            row['end_time'],
            row['status']));
      }
    }
    update(success, body, loans);
  }, 'getLoans.php', data);
}

// returns a different color for each status
Color statusColor(String status) {
  if (status == 'reserved') {
    return Colors.blue.shade50;
  } else if (status == 'active') {
    return Colors.green.shade100;
  } else if (status == 'late') {
    return Colors.red.shade100;
  }
  return Colors.grey.shade300;
}

// shows a list of loans as a ListView
class ShowLoans extends StatelessWidget {
  const ShowLoans(
      {required this.loans,
      this.showStudent = false,
      this.canPickup = false,
      this.action,
      super.key});

  final List<Loan> loans;
  final bool showStudent; // display the name and email of the student
  final bool canPickup; // only the attendant can give the item to the student
  // called when a button is pressed. There are no buttons if it is null
  final Function(Loan loan, String action)? action;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (loans.isEmpty) {
      return const Center(
          child: Text('No loans found', style: TextStyle(fontSize: 18.0)));
    }
    return ListView.builder(
      itemCount: loans.length,
      itemBuilder: (context, index) {
        Loan loan = loans[index];
        bool isReserved = loan.status == 'reserved';
        bool isActive = loan.status == 'active' || loan.status == 'late';
        return Column(children: [
          const SizedBox(height: 10),
          Container(
            color: statusColor(loan.status),
            padding: const EdgeInsets.all(10),
            width: width * 0.9,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loan.item,
                      style: const TextStyle(
                          fontSize: 20.0, fontWeight: FontWeight.bold)),
                  Visibility(
                      visible: showStudent,
                      child: Text('Student: ${loan.student} (${loan.email})',
                          style: const TextStyle(fontSize: 16.0))),
                  Text(loan.toString(), style: const TextStyle(fontSize: 16.0)),
                  Row(children: [
                    Visibility(
                        visible: action != null && canPickup && isReserved,
                        child: ElevatedButton(
                            onPressed: () {
                              action!(loan, 'pickup');
                            },
                            child: const Text('Picked up'))),
                    Visibility(
                        visible: action != null && isReserved,
                        child: ElevatedButton(
                            onPressed: () {
                              action!(loan, 'cancel');
                            },
                            child: const Text('Cancel'))),
                    Visibility(
                        visible: action != null && isActive,
                        child: ElevatedButton(
                            onPressed: () {
                              action!(loan, 'return');
                            },
                            child: const Text('Return'))),
                  ]),
                ]),
          ),
        ]);
      },
    );
  }
}
