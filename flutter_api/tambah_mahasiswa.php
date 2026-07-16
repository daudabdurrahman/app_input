<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$nama = $_POST['nama'];
$username = $_POST['username'];
$password = $_POST['password'];

$role = "mahasiswa";

/*
cek nim sudah ada atau belum
*/
$cek = mysqli_query($koneksi, "SELECT * FROM users WHERE nim='$nim'");

if(mysqli_num_rows($cek) > 0){
    echo json_encode([
        "success" => false,
        "message" => "NIM sudah digunakan"
    ]);
    exit;
}

/*
cek username sudah ada atau belum
*/
$cekUser = mysqli_query($koneksi, "SELECT * FROM users WHERE username='$username'");

if(mysqli_num_rows($cekUser) > 0){
    echo json_encode([
        "success" => false,
        "message" => "Username sudah digunakan"
    ]);
    exit;
}

$query = mysqli_query($koneksi,"
INSERT INTO users
(nama, username, password, role, nim)
VALUES
('$nama','$username','$password','$role','$nim')
");

if($query){
    echo json_encode([
        "success" => true,
        "message" => "Mahasiswa berhasil ditambahkan"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => "Gagal menambahkan mahasiswa"
    ]);
}
?>