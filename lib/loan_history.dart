import 'package:flutter/material.dart';
import 'date_time.dart';
import 'loan.dart';
import 'my_widgets.dart';
import 'option.dart';

// page that allows the admin to browse all the loans
class LoanHistory extends StatefulWidget {
  const LoanHistory({super.key});

  @override
  State<LoanHistory> createState() => _LoanHistoryState();
}

class _LoanHistoryState extends State<LoanHistory> {
  bool _load = false; // used to show the loans or the progress bar
  List<Loan> _loans = [];
  // empty means everything
  String _group = '';
  String _cid = '';
  String _lid = '';
  String _date = '';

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
    getLoans(
        update, {'group': _group, 'cid': _cid, 'lid': _lid, 'date': _date});
  }

  @override
  void initState() {
    super.initState();
    getLoans(update, {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan History'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(children: [
          const SizedBox(height: 15.0),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            MyDropdownMenuWidget(
                title: 'Show',
                width: 160.0,
                options: loanGroups,
                selected: _group,
                update: (id) {
                  _group = id;
                  refresh();
                }),
            MyDropdownMenuWidget(
                title: 'Date',
                width: 160.0,
                options: withAll('All dates', getDays(-90, 60)),
                selected: _date,
                update: (id) {
                  _date = id;
                  refresh();
                }),
          ]),
          const SizedBox(height: 15.0),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            MyDropdownMenuWidget(
                title: 'Category',
                width: 160.0,
                options: withAll('All', categories),
                selected: _cid,
                update: (id) {
                  _cid = id;
                  refresh();
                }),
            MyDropdownMenuWidget(
                title: 'Lab',
                width: 160.0,
                options: withAll('All', labs),
                selected: _lid,
                update: (id) {
                  _lid = id;
                  refresh();
                }),
          ]),
          Flexible(
              child: _load
                  ? ShowLoans(loans: _loans, showStudent: true)
                  : const LoadingWidget()),
        ]),
      ),
    );
  }
}
