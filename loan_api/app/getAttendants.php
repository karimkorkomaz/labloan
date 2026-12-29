<?php
// returns all the attendants with the number of equipment they manage
require 'common.php';
$data = getData();
$pdo = connect();
getUser($pdo, $data, ['admin']);
echo json_encode(run($pdo, "select users.name, users.email, count(equipment.eid) items from users
    left join equipment on users.uid = equipment.uid
    where users.role = 'attendant' group by users.uid, users.name, users.email order by users.name")->fetchAll(PDO::FETCH_ASSOC));
?>
