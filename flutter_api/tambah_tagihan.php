<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$jenis_pembayaran = $_POST['jenis_pembayaran'];
$semester = $_POST['semester'];
$nominal = $_POST['nominal'];

$query = mysqli_query(
    $koneksi,
    "INSERT INTO keuangan(
        nim,
        jenis_pembayaran,
        semester,
        nominal
    ) VALUES (
        '$nim',
        '$jenis_pembayaran',
        '$semester',
        '$nominal'
    )"
);

if($query){
    echo json_encode([
        "success" => true,
        "message" => "Tagihan berhasil ditambahkan"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>