<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$query = mysqli_query(
    $koneksi,
    "SELECT
        nilai.id,
        users.nim,
        users.nama,
        mata_kuliah.nama_mk,
        mata_kuliah.semester,
        mata_kuliah.sks,
        nilai.tugas,
        nilai.uts,
        nilai.uas,
        nilai.nilai_akhir,
        nilai.grade
    FROM nilai
    JOIN users
        ON users.nim = nilai.nim
    JOIN mata_kuliah
        ON mata_kuliah.id = nilai.mata_kuliah_id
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