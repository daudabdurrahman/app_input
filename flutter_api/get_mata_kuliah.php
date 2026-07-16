<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$query = mysqli_query($koneksi,"
SELECT
    mata_kuliah.*,
    users.nama AS nama_dosen
FROM mata_kuliah
LEFT JOIN users
ON users.id = mata_kuliah.dosen_pengampu
ORDER BY
mata_kuliah.semester ASC,
mata_kuliah.kode_mk ASC
");

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);