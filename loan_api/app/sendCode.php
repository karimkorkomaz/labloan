<?php
// sends a code to the email, to verify that it exists
// It receives: email, captcha_id, captcha_answer
require 'common.php';
require 'email.php';
$data = getData();
$pdo = connect();

$email = strtolower(readText($data, 'email', 150));
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    stop(400, 'Email is not valid');
}
checkCaptcha($pdo, $data);
if (run($pdo, "select uid from users where email = ?", [$email])->fetch()) {
    stop(400, 'Email already has an account');
}

$code = (string)random_int(100000, 999999);
// replace: removes the old code of this email if there is one
run($pdo, "replace into email_codes (email, code, attempts, expires_at) values (?, ?, 0, ?)",
    [$email, $code, date('Y-m-d H:i:s', time() + 900)]);
if (!sendEmail($email, 'Your verification code', "Your verification code is $code. It is valid for 15 minutes.")) {
    stop(500, 'Failed to send the email');
}
echo 'Code sent, please check your email';
?>
