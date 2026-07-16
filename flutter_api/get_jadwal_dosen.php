<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$dosen_id = $_GET['dosen_id'];

$query = mysqli_query($koneksi,"
SELECT

jadwal.id,
jadwal.hari,
jadwal.jam_mulai,
jadwal.jam_selesai,
jadwal.ruangan,

mata_kuliah.id AS mk_id,
mata_kuliah.kode_mk,
mata_kuliah.nama_mk,
mata_kuliah.semester,

(
SELECT status
FROM perkuliahan
WHERE jadwal_id=jadwal.id
ORDER BY sesi_ke DESC
LIMIT 1
) AS status,

(
SELECT sesi_ke
FROM perkuliahan
WHERE jadwal_id=jadwal.id
ORDER BY sesi_ke DESC
LIMIT 1
) AS sesi_ke,

(
SELECT id
FROM perkuliahan
WHERE jadwal_id=jadwal.id
ORDER BY sesi_ke DESC
LIMIT 1
) AS perkuliahan_id,

(
SELECT mulai_sesi
FROM perkuliahan
WHERE jadwal_id=jadwal.id
ORDER BY sesi_ke DESC
LIMIT 1
) AS mulai_sesi,

(
SELECT selesai_sesi
FROM perkuliahan
WHERE jadwal_id=jadwal.id
ORDER BY sesi_ke DESC
LIMIT 1
) AS selesai_sesi

FROM jadwal

JOIN mata_kuliah
ON mata_kuliah.id=jadwal.mata_kuliah_id

WHERE mata_kuliah.dosen_pengampu='$dosen_id'

ORDER BY
FIELD(
jadwal.hari,
'Senin',
'Selasa',
'Rabu',
'Kamis',
'Jumat',
'Sabtu'
),
jadwal.jam_mulai
");

$data=[];

while($row=mysqli_fetch_assoc($query)){
    $data[]=$row;
}

echo json_encode($data);
?>