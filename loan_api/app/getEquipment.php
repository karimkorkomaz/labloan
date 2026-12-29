<?php
// returns the equipment with their windows. An attendant gets his equipment
// and an admin gets all the equipment
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['attendant', 'admin']);

$rows = run($pdo, "select equipment.eid, equipment.name, equipment.specs, equipment.bay, equipment.quantity,
    categories.name category, labs.name lab, users.name attendant from equipment
    inner join categories on equipment.cid = categories.cid
    inner join labs on equipment.lid = labs.lid
    inner join users on equipment.uid = users.uid
    where ? = 'admin' or equipment.uid = ? order by equipment.name",
    [$user['role'], $user['uid']])->fetchAll(PDO::FETCH_ASSOC);

$result = [];
foreach ($rows as $row) {
    $row['remaining'] = max(0, $row['quantity'] - maxUsed($pdo, $row['eid'], now(), date('Y-m-d H:i:s', time() + 1)));
    // the last 3 characters of the times are removed, because we don't need the seconds
    $row['windows'] = run($pdo, "select wid, left(start_time, 16) start_time, left(end_time, 16) end_time
        from availability_windows where eid = ? and end_time > ? order by start_time",
        [$row['eid'], now()])->fetchAll(PDO::FETCH_ASSOC);
    $result[] = $row;
}
echo json_encode($result);
?>
