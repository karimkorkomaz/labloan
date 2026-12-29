<?php
// returns the loans. A student gets his loans, an attendant gets the loans of
// his equipment and an admin gets all the loans
// It receives: token, group, cid, lid, date. All except the token can be empty
require 'common.php';
$data = getData();
$pdo = connect();
$user = getUser($pdo, $data, ['student', 'attendant', 'admin']);

$cid = $data['cid'] ?? '';
$lid = $data['lid'] ?? '';
$date = $data['date'] ?? '';
$rows = run($pdo, "select loans.loan_id, loans.status, loans.start_time, loans.end_time,
    equipment.name item, equipment.bay, categories.name category, labs.name lab,
    users.name student, users.email from loans
    inner join equipment on loans.eid = equipment.eid
    inner join categories on equipment.cid = categories.cid
    inner join labs on equipment.lid = labs.lid
    inner join users on loans.uid = users.uid
    where (? = 'admin' or (? = 'student' and loans.uid = ?) or (? = 'attendant' and equipment.uid = ?))
    and (? = '' or equipment.cid = ?) and (? = '' or equipment.lid = ?)
    and (? = '' or ? between date(loans.start_time) and date(loans.end_time))
    order by loans.start_time desc, loans.loan_id desc",
    [$user['role'], $user['role'], $user['uid'], $user['role'], $user['uid'],
    $cid, $cid, $lid, $lid, $date, $date])->fetchAll(PDO::FETCH_ASSOC);

$result = [];
foreach ($rows as $row) {
    // find the group of the loan: upcoming, active or past
    $group = 'past';
    if ($row['status'] == 'reserved') {
        if ($row['end_time'] > now()) {
            $group = 'upcoming';
        } else {
            $row['status'] = 'missed'; // the student did not come
        }
    } else if ($row['status'] == 'active') {
        $group = 'active';
        if ($row['end_time'] <= now()) {
            $row['status'] = 'late';
        }
    }
    $row['start_time'] = substr($row['start_time'], 0, 16); // remove the seconds
    $row['end_time'] = substr($row['end_time'], 0, 16);
    if (($data['group'] ?? '') == '' || $data['group'] == $group) {
        $result[] = $row;
    }
}
echo json_encode($result);
?>
