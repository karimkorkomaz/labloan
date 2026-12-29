<?php
// sends an email using our Google Apps Script, returns true if it was sent
// the code of the script is in the file email_script.gs
function sendEmail($to, $subject, $text) {
    $body = json_encode([
        'secret' => getenv('EMAIL_SECRET'),
        'to' => $to,
        'subject' => $subject,
        'text' => $text
    ]);
    $options = ['http' => [
        'method' => 'POST',
        'header' => 'Content-Type: application/json',
        'content' => $body,
        'timeout' => 12
    ]];
    $result = @file_get_contents((string)getenv('EMAIL_SCRIPT_URL'), false, stream_context_create($options));
    if ($result !== 'sent') {
        // write the reason in the logs of the server
        error_log('email was not sent: ' . substr((string)$result, 0, 200));
        return false;
    }
    return true;
}
?>
