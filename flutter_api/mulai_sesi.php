<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$jadwal_id = $_POST['jadwal_id'];

// Cek apakah masih ada sesi yang sedang berlangsung
$cek = mysqli_query($koneksi,"
SELECT id
FROM perkuliahan
WHERE jadwal_id='$jadwal_id'
AND status='berlangsung'
");

if(mysqli_num_rows($cek)>0){

    echo json_encode([
        "success"=>false,
        "message"=>"Masih ada sesi yang sedang berlangsung."
    ]);

    exit;
}

// Hitung jumlah sesi sebelumnya
$q = mysqli_query($koneksi,"
SELECT COUNT(*) jumlah
FROM perkuliahan
WHERE jadwal_id='$jadwal_id'
");

$row = mysqli_fetch_assoc($q);

$sesi = $row['jumlah'] + 1;

mysqli_query($koneksi,"
INSERT INTO perkuliahan(
jadwal_id,
tanggal,
status,
sesi_ke,
mulai_sesi
)
VALUES(
'$jadwal_id',
CURDATE(),
'draft',
'$sesi',
NOW()
)
");

$id = mysqli_insert_id($koneksi);

echo json_encode([
    "success"=>true,
    "perkuliahan_id"=>$id
]);
?>