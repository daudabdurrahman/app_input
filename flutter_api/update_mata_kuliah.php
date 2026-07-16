<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];
$kode_mk = $_POST['kode_mk'];
$nama_mk = $_POST['nama_mk'];
$sks = $_POST['sks'];
$semester = $_POST['semester'];
$dosen_pengampu = $_POST['dosen_pengampu'];

$result = mysqli_query(
    $koneksi,
    "UPDATE mata_kuliah SET
    kode_mk='$kode_mk',
    nama_mk='$nama_mk',
    sks='$sks',
    semester='$semester',
    dosen_pengampu='$dosen_pengampu'
    WHERE id='$id'"
);

if($result){
    echo json_encode([
        "success" => true
    ]);
}else{
    echo json_encode([
        "success" => false,
        "error" => mysqli_error($koneksi)
    ]);
}
?>