<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$mata_kuliah_id = $_POST['mata_kuliah_id'];

$tugas = $_POST['tugas'];
$uts = $_POST['uts'];
$uas = $_POST['uas'];

/*
Perhitungan nilai akhir
30% tugas
30% uts
40% uas
*/

$nilai_akhir =
($tugas * 0.30) +
($uts * 0.30) +
($uas * 0.40);

/* Grade*/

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

$cek = mysqli_query(
    $koneksi,
    "SELECT *
    FROM nilai
    WHERE nim='$nim'
    AND mata_kuliah_id='$mata_kuliah_id'"
);

if(mysqli_num_rows($cek) > 0){
    echo json_encode([
        "success" => false,
        "message" => "Nilai untuk mata kuliah ini sudah ada"
    ]);
    exit();
}

$query = mysqli_query(
    $koneksi,
    "INSERT INTO nilai(
        nim,
        mata_kuliah_id,
        tugas,
        uts,
        uas,
        nilai_akhir,
        grade
    )
    VALUES(
        '$nim',
        '$mata_kuliah_id',
        '$tugas',
        '$uts',
        '$uas',
        '$nilai_akhir',
        '$grade'
    )"
);

if($query){
    echo json_encode([
        "success" => true,
        "message" => "Nilai berhasil ditambahkan"
    ]);
}else{
    echo json_encode([
        "success" => false,
        "message" => mysqli_error($koneksi)
    ]);
}
?>