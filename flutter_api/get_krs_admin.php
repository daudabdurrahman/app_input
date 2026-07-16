<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$query = mysqli_query(
    $koneksi,
    "SELECT
        krs.id,
        users.nim,
        users.nama,
        mata_kuliah.nama_mk,
        mata_kuliah.kode_mk,
        mata_kuliah.semester,
        mata_kuliah.sks,
        krs.status
    FROM krs
    JOIN users
        ON users.nim = krs.nim
    JOIN mata_kuliah
        ON mata_kuliah.id = krs.mata_kuliah_id
    ORDER BY
        mata_kuliah.semester ASC,
        users.nama ASC"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>