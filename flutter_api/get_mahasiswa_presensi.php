<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$jadwal_id = $_GET['jadwal_id'];

$query = mysqli_query($koneksi,"
SELECT
users.nim,
users.nama
FROM krs
JOIN users
ON users.nim = krs.nim
JOIN jadwal
ON jadwal.mata_kuliah_id = krs.mata_kuliah_id
WHERE
jadwal.id='$jadwal_id'
AND
krs.status='disetujui'
");

$data=[];

while($row=mysqli_fetch_assoc($query)){
    $data[]=$row;
}

echo json_encode($data);