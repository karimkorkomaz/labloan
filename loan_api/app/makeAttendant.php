<?php
// changes a student account to an attendant account. It receives: token, email
require 'common.php';
$data = getData();
$pdo = connect();
getUser($pdo, $data, ['admin']);
$email = strtolower(readText($data, 'email', 150));

$row = run($pdo, "select uid, role from users where email = ?", [$email])->fetch();
if (!$row || $row['role'] != 'student') {
    stop(400, 'There is no student account with this email');
}
$loan = run($pdo, "select loan_id from loans where uid = ? and (status = 'active' or (status = 'reserved' and end_time > ?))",
    [$row['uid'], now()])->fetch();
if ($loan) {
    stop(400, 'This student still has open loans');
}
run($pdo, "update users set role = 'attendant' where uid = ?", [$row['uid']]);
echo 'Attendant added';
?>
