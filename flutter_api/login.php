<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");
include 'koneksi.php';

$username = $_POST['username'];
$password = $_POST['password'];

$query = mysqli_query(
    $koneksi,
    "SELECT * FROM users
    WHERE username='$username'
    AND password='$password'"
);

if(mysqli_num_rows($query) > 0){

    $user = mysqli_fetch_assoc($query);

    echo json_encode([
        "success" => true,
	"id" => $user['id'],
        "role" => $user['role'],
        "nama" => $user['nama'],
        "nim" => $user['nim']
    ]);

}else{

    echo json_encode([
        "success" => false
    ]);
}
?>