<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$dosen_id = $_GET['dosen_id'];

$query = mysqli_query(
    $koneksi,
    "SELECT
        krs.id,
        users.nim,
        users.nama,
        mata_kuliah.nama_mk,
        mata_kuliah.id AS mk_id
    FROM krs
    JOIN users
        ON users.nim = krs.nim
    JOIN mata_kuliah
        ON mata_kuliah.id = krs.mata_kuliah_id
    WHERE
        mata_kuliah.dosen_pengampu = '$dosen_id'
    AND
        krs.status = 'disetujui'"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>