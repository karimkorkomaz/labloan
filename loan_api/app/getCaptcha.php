<?php
// creates a captcha question. The answer is only stored in the database
require 'common.php';
$pdo = connect();
run($pdo, "delete from captchas where expires_at < ?", [now()]);

$x = random_int(2, 9);
$y = random_int(2, 9);
if (random_int(0, 1) == 0) {
    $question = "$x + $y";
    $answer = $x + $y;
} else {
    $question = "$x x $y";
    $answer = $x * $y;
}
$id = bin2hex(random_bytes(16));
run($pdo, "insert into captchas (id, answer, expires_at) values (?, ?, ?)",
    [$id, $answer, date('Y-m-d H:i:s', time() + 600)]);
echo json_encode(['id' => $id, 'question' => $question]);
?>
