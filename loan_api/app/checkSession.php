<?php
// returns the name and role of the user if the session is still valid
require 'common.php';
$data = getData();
$user = getUser(connect(), $data, ['student', 'attendant', 'admin']);
echo json_encode(['name' => $user['name'], 'role' => $user['role']]);
?>
