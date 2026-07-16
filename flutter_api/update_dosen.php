<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];
$nama = $_POST['nama'];
$username = $_POST['username'];
$password = $_POST['password'];

$query = mysqli_query(
    $koneksi,
    "UPDATE users SET
        nama='$nama',
        username='$username',
        password='$password'
    WHERE id='$id'
    AND role='dosen'"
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