<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$query = mysqli_query(
    $koneksi,
    "SELECT
        keuangan.*,
        users.nama
    FROM keuangan
    JOIN users
        ON users.nim = keuangan.nim
    ORDER BY keuangan.id DESC"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>