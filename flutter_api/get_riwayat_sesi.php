<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$jadwal_id=$_GET['jadwal_id'];

$query=mysqli_query($koneksi,"
SELECT
id,
sesi_ke,
tanggal,
status,
materi
FROM perkuliahan
WHERE jadwal_id='$jadwal_id'
ORDER BY sesi_ke ASC
");

$data=[];

while($row=mysqli_fetch_assoc($query)){
    $data[]=$row;
}

echo json_encode($data);
?>