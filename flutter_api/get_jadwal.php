<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$query = mysqli_query(
    $koneksi,
    "SELECT
        jadwal.*,
        mata_kuliah.kode_mk,
        mata_kuliah.nama_mk,
        mata_kuliah.semester,
        mata_kuliah.sks,
        users.nama AS nama_dosen
    FROM jadwal
    JOIN mata_kuliah
        ON jadwal.mata_kuliah_id = mata_kuliah.id
    LEFT JOIN users
        ON mata_kuliah.dosen_pengampu = users.id
    ORDER BY
        mata_kuliah.semester ASC,
        FIELD(
            jadwal.hari,
            'Senin',
            'Selasa',
            'Rabu',
            'Kamis',
            'Jumat'
        ),
        jadwal.jam_mulai ASC"
);

$data = [];

while($row = mysqli_fetch_assoc($query)){
    $data[] = $row;
}

echo json_encode($data);
?>