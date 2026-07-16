<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];

$result = mysqli_query(
    $koneksi,
    "DELETE FROM mata_kuliah
    WHERE id='$id'"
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