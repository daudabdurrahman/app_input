<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = $_POST['id'];

$tugas = $_POST['tugas'];
$uts = $_POST['uts'];
$uas = $_POST['uas'];

$nilai_akhir =
($tugas * 0.30) +
($uts * 0.30) +
($uas * 0.40);

if($nilai_akhir >= 85){
    $grade = "A";
}
elseif($nilai_akhir >= 75){
    $grade = "B";
}
elseif($nilai_akhir >= 65){
    $grade = "C";
}
elseif($nilai_akhir >= 50){
    $grade = "D";
}
else{
    $grade = "E";
}

$query = mysqli_query(
    $koneksi,
    "UPDATE nilai
    SET
        tugas='$tugas',
        uts='$uts',
        uas='$uas',
        nilai_akhir='$nilai_akhir',
        grade='$grade'
    WHERE id='$id'"
);

if($query){
    echo json_encode([
        "success" => true,
        "message" => "Nilai berhasil diupdate"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>