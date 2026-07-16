<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];

$query = mysqli_query(
    $koneksi,
    "DELETE FROM jadwal WHERE id='$id'"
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