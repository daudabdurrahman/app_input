<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$mata_kuliah_id = $_POST['mata_kuliah_id'];
$hari = $_POST['hari'];
$jam_mulai = $_POST['jam_mulai'];
$jam_selesai = $_POST['jam_selesai'];
$ruangan = $_POST['ruangan'];

$query = mysqli_query(
    $koneksi,
    "INSERT INTO jadwal(
        mata_kuliah_id,
        hari,
        jam_mulai,
        jam_selesai,
        ruangan
    )
    VALUES(
        '$mata_kuliah_id',
        '$hari',
        '$jam_mulai',
        '$jam_selesai',
        '$ruangan'
    )"
);

if($query){
    echo json_encode([
        "success" => true,
        "message" => "Jadwal berhasil ditambahkan"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>