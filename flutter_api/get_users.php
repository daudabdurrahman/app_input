<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include 'koneksi.php';

$role = $_GET['role'];

$query = mysqli_query(
    $koneksi,
    "SELECT * FROM users WHERE role='$role'"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>