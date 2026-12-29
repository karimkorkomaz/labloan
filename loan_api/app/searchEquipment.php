<?php
// returns the equipment that a student can borrow in the selected time
// It receives: token, cid, lid, start, end. cid and lid can be empty
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['student']);
$start = getTime($data, 'start');
$end = getTime($data, 'end');
checkLoanTimes($start, $end);
if (studentBusy($pdo, $user['uid'], $start, $end)) {
    stop(400, 'You already have a loan in this time');
}

$cid = $data['cid'] ?? '';
$lid = $data['lid'] ?? '';
// the time must be inside one of the windows of the equipment
$rows = run($pdo, "select equipment.eid, equipment.name, equipment.specs, equipment.bay, equipment.quantity,
    categories.name category, labs.name lab, users.name attendant from equipment
    inner join categories on equipment.cid = categories.cid
    inner join labs on equipment.lid = labs.lid
    inner join users on equipment.uid = users.uid
    where (? = '' or equipment.cid = ?) and (? = '' or equipment.lid = ?)
    and exists (select wid from availability_windows where availability_windows.eid = equipment.eid
    and start_time <= ? and end_time >= ?) order by equipment.name",
    [$cid, $cid, $lid, $lid, $start, $end])->fetchAll(PDO::FETCH_ASSOC);

$result = [];
foreach ($rows as $row) {
    $row['remaining'] = $row['quantity'] - maxUsed($pdo, $row['eid'], $start, $end);
    $row['windows'] = [];
    if ($row['remaining'] > 0) {
        $result[] = $row;
    }
}
echo json_encode($result);
?>
