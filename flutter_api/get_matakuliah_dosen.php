<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$dosen_id = $_GET['dosen_id'];

$query = mysqli_query($koneksi,"
SELECT
    mata_kuliah.id,
    mata_kuliah.kode_mk,
    mata_kuliah.nama_mk,
    mata_kuliah.semester,

    (
        SELECT COUNT(*)
        FROM krs
        WHERE
            krs.mata_kuliah_id = mata_kuliah.id
            AND krs.status='disetujui'
    ) AS jumlah_mahasiswa

FROM mata_kuliah
WHERE mata_kuliah.dosen_pengampu='$dosen_id'
ORDER BY mata_kuliah.semester ASC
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