import 'package:flutter/material.dart';
import 'api.dart';
import 'loan.dart';
import 'my_widgets.dart';
import 'option.dart';

// page that displays the loans of the student
class MyLoans extends StatefulWidget {
  const MyLoans({super.key});

  @override
  State<MyLoans> createState() => _MyLoansState();
}

class _MyLoansState extends State<MyLoans> {
  bool _load = false; // used to show the loans or the progress bar
  List<Loan> _loans = [];
  String _group = ''; // empty means all loans

  // called after the loans are retrieved from the database
  void update(bool success, String msg, List<Loan> loans) {
    if (!mounted) return;
    setState(() {
      _load = true;
      _loans = loans;
    });
    if (!success) {
      showMessage(context, msg);
    }
  }

  void refresh() {
    setState(() {
      _load = false;
    });
    getLoans(update, {'group': _group});
  }

  // called when the user presses one of the buttons of a loan
  void changeLoan(Loan loan, String action) {
    setState(() {
      _load = false;
    });
    sendRequest((success, msg) {
      if (!mounted) return;
      showMessage(context, msg);
      refresh();
    }, 'updateLoan.php', {'loan_id': loan.loanId, 'action': action});
  }

  @override
  void initState() {
    super.initState();
    getLoans(update, {'group': _group});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              onPressed: _load ? refresh : null,
              icon: const Icon(Icons.refresh))
        ],
        title: const Text('My Loans'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: !_load
          ? const LoadingWidget()
          : Center(
              child: Column(children: [
                const SizedBox(height: 15.0),
                MyDropdownMenuWidget(
                    title: 'Show',
                    options: loanGroups,
                    selected: _group,
                    update: (id) {
                      _group = id;
                      refresh();
                    }),
                Flexible(
                    child: ShowLoans(
                        loans: _loans,
                        action: changeLoan)),
              ]),
            ),
    );
  }
}
