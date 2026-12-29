<?php
// changes the status of a loan. It receives: token, loan_id, action
// action is cancel, pickup or return
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['student', 'attendant']);
$action = $data['action'] ?? '';

$pdo->beginTransaction();
$loan = run($pdo, "select loans.*, equipment.quantity, equipment.uid attendant from loans
    inner join equipment on loans.eid = equipment.eid where loans.loan_id = ? for update",
    [$data['loan_id'] ?? ''])->fetch();
$owner = $user['role'] == 'student' ? 'uid' : 'attendant';
if (!$loan || $loan[$owner] != $user['uid']) {
    stop(400, 'Loan not found');
}

if ($action == 'cancel' && $loan['status'] == 'reserved') {
    $status = 'cancelled';
} else if ($action == 'return' && $loan['status'] == 'active') {
    $status = 'returned';
} else if ($action == 'pickup' && $loan['status'] == 'reserved' && $user['role'] == 'attendant') {
    if (now() < $loan['start_time'] || now() >= $loan['end_time']) {
        stop(400, 'Pickup is only allowed during the loan time');
    }
    // a late loan may still have the unit
    $row = run($pdo, "select count(*) total from loans where eid = ? and status = 'active'", [$loan['eid']])->fetch();
    if ($row['total'] >= $loan['quantity']) {
        stop(400, 'All units are still with other students');
    }
    $status = 'active';
} else {
    stop(400, 'Not allowed');
}
run($pdo, "update loans set status = ? where loan_id = ?", [$status, $loan['loan_id']]);
$pdo->commit();
echo "Loan is $status";
?>
