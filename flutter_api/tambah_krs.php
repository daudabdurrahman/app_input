<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$mata_kuliah_id = $_POST['mata_kuliah_id'];


$cek = mysqli_query(
    $koneksi,
    "SELECT * FROM krs
    WHERE nim='$nim'
    AND mata_kuliah_id='$mata_kuliah_id'"
);

if(mysqli_num_rows($cek) > 0){
    echo json_encode([
        "success" => false,
        "message" => "Mata kuliah sudah diambil"
    ]);
    exit;
}

$query = mysqli_query(
    $koneksi,
    "INSERT INTO krs(nim, mata_kuliah_id, status)
    VALUES('$nim', '$mata_kuliah_id', 'pending')"
);

if($query){
    echo json_encode([
        "success" => true,
        "message" => "KRS berhasil ditambahkan"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>