<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");
include "koneksi.php";

$username_lama = $_POST['username_lama'];
$username_baru = $_POST['username_baru'];
$password = $_POST['password'];

$result = mysqli_query(
    $koneksi,
    "UPDATE users SET
    username='$username_baru',
    password='$password'
    WHERE username='$username_lama'"
);

if($result){
    echo json_encode([
        "success" => true
    ]);
}else{
    echo json_encode([
        "success" => false
    ]);
}

?>