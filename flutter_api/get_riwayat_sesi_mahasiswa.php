<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$jadwal_id = $_GET['jadwal_id'];

$query = mysqli_query($koneksi,"
SELECT
    perkuliahan.id,
    perkuliahan.sesi_ke,
    perkuliahan.tanggal,
    perkuliahan.status,
    perkuliahan.materi,
    perkuliahan.berita_acara,

    jadwal.hari,
    jadwal.jam_mulai,
    jadwal.jam_selesai,
    jadwal.ruangan

FROM perkuliahan

JOIN jadwal
ON jadwal.id = perkuliahan.jadwal_id

WHERE perkuliahan.jadwal_id='$jadwal_id'

ORDER BY perkuliahan.sesi_ke ASC
");

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>