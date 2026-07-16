<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];
$mata_kuliah_id = $_POST['mata_kuliah_id'];
$hari = $_POST['hari'];
$jam_mulai = $_POST['jam_mulai'];
$jam_selesai = $_POST['jam_selesai'];
$ruangan = $_POST['ruangan'];

$query = mysqli_query(
    $koneksi,
    "UPDATE jadwal SET
        mata_kuliah_id='$mata_kuliah_id',
        hari='$hari',
        jam_mulai='$jam_mulai',
        jam_selesai='$jam_selesai',
        ruangan='$ruangan'
    WHERE id='$id'"
);

if($query){
    echo json_encode([
        "success" => true
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>