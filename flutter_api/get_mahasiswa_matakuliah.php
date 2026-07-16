<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$mk_id = $_GET['mk_id'];

$query = mysqli_query($koneksi,"
SELECT
    users.nim,
    users.nama
FROM krs
INNER JOIN users
ON users.nim = krs.nim
WHERE
    krs.mata_kuliah_id='$mk_id'
    AND krs.status='disetujui'
    AND users.role='mahasiswa'
ORDER BY users.nama ASC
");

if(!$query){
    die(mysqli_error($koneksi));
}

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>