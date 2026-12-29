<?php
// creates a student account. It receives: email, code, name, password
require 'common.php';
$data = getData();
$pdo = connect();

$email = strtolower(readText($data, 'email', 150));
$code = readText($data, 'code', 6);
$name = readText($data, 'name', 100);
$password = $data['password'] ?? '';
if (strlen($password) < 6 || strlen($password) > 70) {
    stop(400, 'Password must be at least 6 characters');
}

// the user can only try 5 times
$changed = run($pdo, "update email_codes set attempts = attempts + 1 where email = ? and attempts < 5 and expires_at > ?",
    [$email, now()])->rowCount();
if ($changed == 0) {
    stop(400, 'Code expired, please request a new code');
}
$row = run($pdo, "select code from email_codes where email = ?", [$email])->fetch();
if (!$row || $row['code'] !== $code) {
    stop(400, 'Wrong code');
}
if (run($pdo, "select uid from users where email = ?", [$email])->fetch()) {
    stop(400, 'Email already has an account');
}
run($pdo, "insert into users (name, email, password) values (?, ?, ?)",
    [$name, $email, password_hash($password, PASSWORD_DEFAULT)]);
run($pdo, "delete from email_codes where email = ?", [$email]);
echo 'Account created, you can login now';
?>
