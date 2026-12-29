<?php
// removes the session
require 'common.php';
$data = getData();
run(connect(), "delete from sessions where token = ?", [$data['token'] ?? '']);
echo 'Logged out';
?>
