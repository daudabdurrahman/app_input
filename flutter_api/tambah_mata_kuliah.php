<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$kode_mk = $_POST['kode_mk'];
$nama_mk = $_POST['nama_mk'];
$sks = $_POST['sks'];
$semester = $_POST['semester'];
$dosen_pengampu = $_POST['dosen_pengampu'];

$query = mysqli_query(
    $koneksi,
    "INSERT INTO mata_kuliah(
        kode_mk,
        nama_mk,
        sks,
        semester,
        dosen_pengampu
    ) VALUES(
        '$kode_mk',
        '$nama_mk',
        '$sks',
        '$semester',
        '$dosen_pengampu'
    )"
);

echo json_encode([
    "success" => $query
]);
?>