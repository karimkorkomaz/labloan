<?php
// returns the 5 students with most loans and the 5 most borrowed equipment
require 'common.php';
$data = getData();
$pdo = connect();
getUser($pdo, $data, ['admin']);
$students = run($pdo, "select users.name, count(*) total from loans
    inner join users on loans.uid = users.uid where loans.status <> 'cancelled'
    group by users.uid, users.name order by total desc, users.name limit 5")->fetchAll(PDO::FETCH_ASSOC);
$items = run($pdo, "select equipment.name, count(*) total from loans
    inner join equipment on loans.eid = equipment.eid where loans.status <> 'cancelled'
    group by equipment.eid, equipment.name order by total desc, equipment.name limit 5")->fetchAll(PDO::FETCH_ASSOC);
echo json_encode(['students' => $students, 'items' => $items]);
?>
