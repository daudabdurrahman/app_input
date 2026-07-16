<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$nim = isset($_POST['nim']) ? $_POST['nim'] : '';
$nama = isset($_POST['nama']) ? $_POST['nama'] : '';
$username = isset($_POST['username']) ? $_POST['username'] : '';
$password = isset($_POST['password']) ? $_POST['password'] : '';
$role = isset($_POST['role']) ? $_POST['role'] : 'mahasiswa';

if(
    empty($nama) ||
    empty($username) ||
    empty($password)
){
    echo json_encode([
        "success" => false,
        "message" => "Data tidak boleh kosong"
    ]);
    exit;
}

/*
|--------------------------------------------------------------------------
| Cek NIM hanya untuk mahasiswa
|--------------------------------------------------------------------------
*/
if($role == "mahasiswa"){

    $cekNim = mysqli_query(
        $koneksi,
        "SELECT * FROM users WHERE nim='$nim'"
    );

    if(mysqli_num_rows($cekNim) > 0){
        echo json_encode([
            "success" => false,
            "message" => "NIM sudah terdaftar"
        ]);
        exit;
    }
}

$result = mysqli_query(
    $koneksi,
    "INSERT INTO users(nim,nama,username,password,role)
    VALUES(
        '$nim',
        '$nama',
        '$username',
        '$password',
        '$role'
    )"
);

if($result){
    echo json_encode([
        "success" => true,
        "message" => "Registrasi berhasil"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}

?>