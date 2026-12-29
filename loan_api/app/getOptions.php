<?php
// returns the categories and labs, used to fill the dropdowns
require 'common.php';
$pdo = connect();
$categories = run($pdo, "select cid id, name from categories order by name")->fetchAll(PDO::FETCH_ASSOC);
$labs = run($pdo, "select lid id, name from labs order by name")->fetchAll(PDO::FETCH_ASSOC);
echo json_encode(['categories' => $categories, 'labs' => $labs]);
?>
