<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$nama = $_POST['nama'];
$jurusan = $_POST['jurusan'];
$alamat = $_POST['alamat'];

$query = mysqli_query(
    $koneksi,
    "UPDATE users SET
    nama='$nama',
    jurusan='$jurusan',
    alamat='$alamat'
    WHERE nim='$nim'"
);

echo json_encode([
    "success" => $query
]);
?>