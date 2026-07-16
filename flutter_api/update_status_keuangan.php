<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];
$status = $_POST['status'];

mysqli_query(
    $koneksi,
    "UPDATE keuangan
     SET status='$status'
     WHERE id='$id'"
);

echo json_encode([
    "success"=>true
]);

?>