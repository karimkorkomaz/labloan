<?php
// creates a session for 24 hours. It receives: email, password, captcha_id, captcha_answer
require 'common.php';
$data = getData();
$pdo = connect();
checkCaptcha($pdo, $data);

$user = run($pdo, "select * from users where email = ?", [strtolower(trim($data['email'] ?? ''))])->fetch();
if (!$user || !password_verify($data['password'] ?? '', $user['password'])) {
    stop(400, 'Wrong email or password');
}
run($pdo, "delete from sessions where expires_at < ?", [now()]);
$token = bin2hex(random_bytes(32));
run($pdo, "insert into sessions (token, uid, expires_at) values (?, ?, ?)",
    [$token, $user['uid'], date('Y-m-d H:i:s', time() + 24 * 60 * 60)]);
echo json_encode(['token' => $token, 'name' => $user['name'], 'role' => $user['role']]);
?>
