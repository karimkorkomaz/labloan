<?php
// removes a window. It receives: token, eid, wid
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['attendant']);

$pdo->beginTransaction();
$item = getMyEquipment($pdo, $data['eid'] ?? '', $user['uid']);
run($pdo, "delete from availability_windows where wid = ? and eid = ?", [$data['wid'] ?? '', $item['eid']]);
checkLoansInsideWindows($pdo, $item['eid']);
$pdo->commit();
echo 'Window deleted';
?>
