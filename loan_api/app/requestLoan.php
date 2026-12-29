<?php
// reserves one unit for the student. It receives: token, eid, start, end
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['student']);
$start = getTime($data, 'start');
$end = getTime($data, 'end');
checkLoanTimes($start, $end);
$eid = $data['eid'] ?? '';

$pdo->beginTransaction();
// for update: if two requests come at the same moment, the second one waits
run($pdo, "select uid from users where uid = ? for update", [$user['uid']])->fetch();
$item = run($pdo, "select quantity from equipment where eid = ? for update", [$eid])->fetch();
if (!$item) {
    stop(400, 'Equipment not found');
}
if (studentBusy($pdo, $user['uid'], $start, $end)) {
    stop(400, 'You already have a loan in this time');
}
$window = run($pdo, "select wid from availability_windows where eid = ? and start_time <= ? and end_time >= ?",
    [$eid, $start, $end])->fetch();
if (!$window) {
    stop(400, 'Equipment is not available in this time');
}
if (maxUsed($pdo, $eid, $start, $end) >= $item['quantity']) {
    stop(400, 'No units left in this time');
}
run($pdo, "insert into loans (eid, uid, start_time, end_time) values (?, ?, ?, ?)",
    [$eid, $user['uid'], $start, $end]);
$pdo->commit();
echo 'Loan reserved';
?>
