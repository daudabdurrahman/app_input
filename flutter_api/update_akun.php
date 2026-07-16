<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");
include "koneksi.php";

$nim = $_POST['nim'];
$username = $_POST['username'];
$password = $_POST['password'];

$query = mysqli_query(
    $koneksi,
    "UPDATE users SET
    username='$username',
    password='$password'
    WHERE nim='$nim'"
);

echo json_encode([
    "success"=>$query
]);
?>