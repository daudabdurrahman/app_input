<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];

$query = mysqli_query(
    $koneksi,
    "UPDATE krs
    SET status='disetujui'
    WHERE id='$id'"
);

echo json_encode([
    "success" => $query
]);
?>