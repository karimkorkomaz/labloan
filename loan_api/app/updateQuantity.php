<?php
// changes the number of units. It receives: token, eid, quantity
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['attendant']);
$quantity = getQuantity($data);

$pdo->beginTransaction();
$item = getMyEquipment($pdo, $data['eid'] ?? '', $user['uid']);
if ($quantity < $item['quantity']) {
    $used = maxUsed($pdo, $item['eid'], now(), '9999-12-31 00:00:00');
    if ($quantity < $used) {
        stop(400, "Not allowed, $used units are needed for the current loans");
    }
} else {
    checkCapacity($pdo, $item['lid'], $item['eid'], $quantity);
}
run($pdo, "update equipment set quantity = ? where eid = ?", [$quantity, $item['eid']]);
$pdo->commit();
echo 'Quantity updated';
?>
