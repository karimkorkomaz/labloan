import 'package:flutter/material.dart';
import 'api.dart';
import 'loan.dart';
import 'my_widgets.dart';
import 'option.dart';

// page that displays the loans of the equipment managed by the attendant
class AttendantLoans extends StatefulWidget {
  const AttendantLoans({super.key});

  @override
  State<AttendantLoans> createState() => _AttendantLoansState();
}

class _AttendantLoansState extends State<AttendantLoans> {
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
        title: const Text('Student Loans'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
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
                        showStudent: true,
                        canPickup: true,
                        action: changeLoan)),
              ]),
            ),
    );
  }
}
