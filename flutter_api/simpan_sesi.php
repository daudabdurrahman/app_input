<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$perkuliahan_id = $_POST['perkuliahan_id'];
$materi = $_POST['materi'];
$berita_acara = $_POST['berita_acara'];

mysqli_query($koneksi,"
UPDATE perkuliahan
SET
materi='$materi',
berita_acara='$berita_acara',
status='berlangsung'
WHERE id='$perkuliahan_id'
");

$presensi = json_decode($_POST['presensi'], true);

foreach($presensi as $item){

    $nim = $item['nim'];
    $status = $item['status'];

    // supaya tidak dobel jika tombol simpan ditekan lagi
    mysqli_query($koneksi,"
    DELETE FROM presensi
    WHERE
    perkuliahan_id='$perkuliahan_id'
    AND
    nim='$nim'
    ");

    mysqli_query($koneksi,"
    INSERT INTO presensi(
        perkuliahan_id,
        nim,
        status
    )
    VALUES(
        '$perkuliahan_id',
        '$nim',
        '$status'
    )
    ");

}

echo json_encode([
    "success"=>true
]);

?>