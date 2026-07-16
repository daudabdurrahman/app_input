<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_GET['nim'];

$query = mysqli_query($koneksi,"
SELECT
    jadwal.id AS jadwal_id,

    jadwal.hari,
    jadwal.jam_mulai,
    jadwal.jam_selesai,
    jadwal.ruangan,

    mata_kuliah.nama_mk,
    mata_kuliah.kode_mk,
    mata_kuliah.semester,

    users.nama AS dosen

FROM krs

JOIN mata_kuliah
ON mata_kuliah.id = krs.mata_kuliah_id

JOIN jadwal
ON jadwal.mata_kuliah_id = mata_kuliah.id

LEFT JOIN users
ON users.id = mata_kuliah.dosen_pengampu

WHERE
krs.nim='$nim'
AND krs.status='disetujui'

ORDER BY
mata_kuliah.semester ASC
");
if(!$query){
    die(mysqli_error($koneksi));
}
$data=[];

while($row=mysqli_fetch_assoc($query)){
    $data[]=$row;
}

echo json_encode($data);
?>