<?php
// adds or changes a window. It receives: token, eid, wid, start, end
// wid is 0 for a new window
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['attendant']);
$start = getTime($data, 'start');
$end = getTime($data, 'end');
$wid = (int)($data['wid'] ?? 0);

$pdo->beginTransaction();
$item = getMyEquipment($pdo, $data['eid'] ?? '', $user['uid']);
checkWindow($pdo, $item['eid'], $wid, $start, $end);
if ($wid == 0) {
    run($pdo, "insert into availability_windows (eid, start_time, end_time) values (?, ?, ?)",
        [$item['eid'], $start, $end]);
} else {
    run($pdo, "update availability_windows set start_time = ?, end_time = ? where wid = ? and eid = ?",
        [$start, $end, $wid, $item['eid']]);
    checkLoansInsideWindows($pdo, $item['eid']);
}
$pdo->commit();
echo 'Window saved';
?>
