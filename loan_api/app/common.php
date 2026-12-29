<?php
// this file is included by all the other pages
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Content-Type: application/json; charset=utf-8");
// allow the app to call the API when it runs in a web browser (Chrome)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}
// all the times in the database are in Lebanon time
date_default_timezone_set('Asia/Beirut');

// this function is called when there is an error that we did not catch
set_exception_handler(function ($e) {
    error_log($e->getMessage());
    stop(500, 'database error');
});

// opens a connection to the database
function connect() {
    // Retrieve database credentials from environment variables
    $host     = getenv('DB_HOST');
    $port     = getenv('DB_PORT');
    $dbname   = getenv('DB_NAME');
    $username = getenv('DB_USERNAME');
    $password = getenv('DB_PASSWORD');

    $dsn = "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4";
    $pdo = new PDO($dsn, $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    return $pdo;
}

// stops the page and returns an error message
// if a transaction is open, the database will undo it
function stop($code, $message) {
    http_response_code($code);
    die($message);
}

// runs a query, each ? is replaced by a value to protect from SQL injection
function run($pdo, $sql, $values = []) {
    $stmt = $pdo->prepare($sql);
    $stmt->execute($values);
    return $stmt;
}

// reads the JSON object sent by the app
function getData() {
    $data = json_decode(file_get_contents('php://input'), true);
    if (!is_array($data)) {
        stop(400, 'wrong data');
    }
    return $data;
}

// returns a text field from the data, and stops if it is empty or too long
function readText($data, $field, $max) {
    $text = trim($data[$field] ?? '');
    if ($text == '' || mb_strlen($text) > $max) {
        stop(400, "wrong $field");
    }
    return $text;
}

// returns the current time
function now() {
    return date('Y-m-d H:i:s');
}

// returns the logged in user, and stops if the session is wrong or expired
// or if the user does not have one of the allowed roles
function getUser($pdo, $data, $roles) {
    $user = run($pdo, "select users.uid, users.name, users.role from sessions
        inner join users on sessions.uid = users.uid
        where sessions.token = ? and sessions.expires_at > ?",
        [$data['token'] ?? '', now()])->fetch(PDO::FETCH_ASSOC);
    if (!$user) {
        stop(401, 'Session expired, please logout and login again');
    }
    if (!in_array($user['role'], $roles)) {
        stop(403, 'not allowed');
    }
    return $user;
}

// checks the captcha answer. A captcha can only be used once
function checkCaptcha($pdo, $data) {
    $id = $data['captcha_id'] ?? '';
    $row = run($pdo, "select answer from captchas where id = ? and expires_at > ?", [$id, now()])->fetch();
    $deleted = run($pdo, "delete from captchas where id = ?", [$id])->rowCount();
    if (!$row || $deleted == 0 || trim($data['captcha_answer'] ?? '') !== (string)$row['answer']) {
        stop(400, 'Wrong captcha answer');
    }
}

// reads a time like 2026-12-29 14:00 from the data
function getTime($data, $field) {
    $text = $data[$field] ?? '';
    $time = DateTime::createFromFormat('Y-m-d H:i', $text);
    if (!$time || $time->format('Y-m-d H:i') != $text) {
        stop(400, "wrong $field");
    }
    return "$text:00";
}

// returns the maximum number of units that are used at the same moment
// between start and end. A loan that is late still uses its unit
function maxUsed($pdo, $eid, $start, $end) {
    $loans = run($pdo, "select start_time, if(status = 'active' and end_time <= ?, '9999-12-31 00:00:00', end_time) last_time
        from loans where eid = ? and status in ('reserved', 'active') and start_time < ?
        having last_time > ?", [now(), $eid, $end, $start])->fetchAll(PDO::FETCH_ASSOC);
    $max = 0;
    foreach ($loans as $loan) {
        // count how many loans are open when this loan starts
        $moment = max($loan['start_time'], $start);
        $count = 0;
        foreach ($loans as $other) {
            if ($other['start_time'] <= $moment && $other['last_time'] > $moment) {
                $count++;
            }
        }
        $max = max($max, $count);
    }
    return $max;
}

// returns true if the student has another loan at the same time
function studentBusy($pdo, $uid, $start, $end) {
    $row = run($pdo, "select loan_id from loans where uid = ? and status in ('reserved', 'active')
        and start_time < ? and (end_time > ? or (status = 'active' and end_time <= ?))",
        [$uid, $end, $start, now()])->fetch();
    return $row ? true : false;
}

// checks the times selected by the student
function checkLoanTimes($start, $end) {
    if ($start >= $end) {
        stop(400, 'Return time must be after pickup time');
    }
    if ($start < date('Y-m-d H:00:00')) {
        stop(400, 'Pickup time is in the past');
    }
}

// stops if the lab does not have enough capacity for the units
function checkCapacity($pdo, $lid, $eid, $quantity) {
    // for update: other requests must wait until we finish
    $lab = run($pdo, "select capacity from labs where lid = ? for update", [$lid])->fetch();
    if (!$lab) {
        stop(400, 'wrong lab');
    }
    $used = run($pdo, "select sum(quantity) total from equipment where lid = ? and eid <> ?", [$lid, $eid])->fetch();
    $free = $lab['capacity'] - $used['total'];
    if ($quantity > $free) {
        stop(400, "The lab only has space for $free units");
    }
}

// reads a quantity from the data
function getQuantity($data) {
    $quantity = (string)($data['quantity'] ?? '');
    if (!ctype_digit($quantity) || $quantity < 1 || $quantity > 10000) {
        stop(400, 'wrong quantity');
    }
    return (int)$quantity;
}

// returns the equipment if it is managed by the attendant
// for update: other requests on the same equipment must wait until we finish
function getMyEquipment($pdo, $eid, $uid) {
    $row = run($pdo, "select * from equipment where eid = ? and uid = ? for update", [$eid, $uid])->fetch();
    if (!$row) {
        stop(400, 'Equipment not found');
    }
    return $row;
}

// stops if a window overlaps with another window of the same equipment
function checkWindow($pdo, $eid, $wid, $start, $end) {
    if ($start >= $end) {
        stop(400, 'End time must be after start time');
    }
    if ($end <= now()) {
        stop(400, 'End time is in the past');
    }
    $row = run($pdo, "select wid from availability_windows
        where eid = ? and wid <> ? and start_time < ? and end_time > ?", [$eid, $wid, $end, $start])->fetch();
    if ($row) {
        stop(400, 'The window overlaps with another window');
    }
}

// stops if there is an open loan that is not inside any window
function checkLoansInsideWindows($pdo, $eid) {
    $row = run($pdo, "select loan_id from loans where eid = ? and status in ('reserved', 'active') and end_time > ?
        and not exists (select wid from availability_windows where availability_windows.eid = loans.eid
        and availability_windows.start_time <= loans.start_time
        and availability_windows.end_time >= loans.end_time)", [$eid, now()])->fetch();
    if ($row) {
        stop(400, 'Not allowed, there are loans in this window');
    }
}
?>
