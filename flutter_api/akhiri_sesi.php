<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$perkuliahan_id = $_POST['perkuliahan_id'];

mysqli_query($koneksi,"
UPDATE perkuliahan
SET
status='selesai',
selesai_sesi=NOW()
WHERE id='$perkuliahan_id'
");

echo json_encode([
    "success"=>true
]);
?>