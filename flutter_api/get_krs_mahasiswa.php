<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_GET['nim'];

$query = mysqli_query(
    $koneksi,
    "SELECT
        krs.id,
        mata_kuliah.nama_mk,
        mata_kuliah.kode_mk,
        mata_kuliah.sks,
	mata_kuliah.semester,
        krs.status
    FROM krs
    JOIN mata_kuliah
        ON mata_kuliah.id = krs.mata_kuliah_id
    WHERE krs.nim='$nim'
    ORDER BY
mata_kuliah.semester ASC,
mata_kuliah.kode_mk ASC"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>