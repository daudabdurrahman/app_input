<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nama = $_POST['nama'];
$username = $_POST['username'];
$password = $_POST['password'];

$role = "dosen";

$cek = mysqli_query(
    $koneksi,
    "SELECT * FROM users
    WHERE username='$username'"
);

if(mysqli_num_rows($cek) > 0){
    echo json_encode([
        "success" => false,
        "message" => "Username sudah digunakan"
    ]);
    exit();
}

$query = mysqli_query(
    $koneksi,
    "INSERT INTO users(
        nama,
        username,
        password,
        role
    )
    VALUES(
        '$nama',
        '$username',
        '$password',
        '$role'
    )"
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