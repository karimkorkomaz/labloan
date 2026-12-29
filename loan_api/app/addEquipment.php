<?php
// adds equipment with its first window
// It receives: token, name, specs, bay, quantity, cid, lid, start, end
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['attendant']);
$name = readText($data, 'name', 100);
$specs = readText($data, 'specs', 500);
$bay = readText($data, 'bay', 50);
$quantity = getQuantity($data);
$start = getTime($data, 'start');
$end = getTime($data, 'end');

$pdo->beginTransaction();
checkCapacity($pdo, $data['lid'] ?? '', 0, $quantity);
checkWindow($pdo, 0, 0, $start, $end);
run($pdo, "insert into equipment (name, specs, bay, quantity, cid, lid, uid) values (?, ?, ?, ?, ?, ?, ?)",
    [$name, $specs, $bay, $quantity, $data['cid'] ?? '', $data['lid'], $user['uid']]);
run($pdo, "insert into availability_windows (eid, start_time, end_time) values (?, ?, ?)",
    [$pdo->lastInsertId(), $start, $end]);
$pdo->commit();
echo 'Equipment added';
?>
