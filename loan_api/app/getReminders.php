<?php
// returns reminders for the loans that start or must be returned in the next hour
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['student', 'attendant']);

$now = now();
$hour = date('Y-m-d H:i:s', time() + 60 * 60);
$rows = run($pdo, "select loans.*, equipment.name item, users.name student from loans
    inner join equipment on loans.eid = equipment.eid
    inner join users on loans.uid = users.uid
    where ((? = 'student' and loans.uid = ?) or (? = 'attendant' and equipment.uid = ?))
    and ((status = 'reserved' and start_time > ? and start_time <= ?) or (status = 'active' and end_time <= ?))
    order by loans.start_time",
    [$user['role'], $user['uid'], $user['role'], $user['uid'], $now, $hour, $hour])->fetchAll(PDO::FETCH_ASSOC);

$result = [];
foreach ($rows as $row) {
    $text = $row['item'];
    if ($user['role'] == 'attendant') {
        $text = $text . ' (' . $row['student'] . ')';
    }
    if ($row['status'] == 'reserved') {
        $text = $text . ': pickup at ' . substr($row['start_time'], 11, 5);
    } else if ($row['end_time'] > $now) {
        $text = $text . ': return at ' . substr($row['end_time'], 11, 5);
    } else {
        $text = $text . ': late, it was due ' . substr($row['end_time'], 0, 16);
    }
    $result[] = $text;
}
echo json_encode($result);
?>
