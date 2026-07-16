<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_GET['nim'];

$query = mysqli_query(
    $koneksi,
    "SELECT
    nilai.*,
    mata_kuliah.kode_mk,
    mata_kuliah.nama_mk,
    mata_kuliah.sks,
    mata_kuliah.semester
FROM nilai
JOIN mata_kuliah
ON mata_kuliah.id = nilai.mata_kuliah_id
WHERE nilai.nim='$nim'
ORDER BY mata_kuliah.semester ASC"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>