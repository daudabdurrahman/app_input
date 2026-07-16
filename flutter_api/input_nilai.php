<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_POST['nim'];
$mata_kuliah_id = $_POST['mata_kuliah_id'];
$dosen_id = $_POST['dosen_id'];
$tugas = $_POST['tugas'];
$uts = $_POST['uts'];
$uas = $_POST['uas'];

$nilai_akhir = ($tugas * 0.3) + ($uts * 0.3) + ($uas * 0.4);

if($nilai_akhir >= 85){
    $grade = "A";
}else if($nilai_akhir >= 70){
    $grade = "B";
}else if($nilai_akhir >= 60){
    $grade = "C";
}else if($nilai_akhir >= 50){
    $grade = "D";
}else{
    $grade = "E";
}

$cek = mysqli_query(
    $koneksi,
    "SELECT * FROM nilai
    WHERE nim='$nim'
    AND mata_kuliah_id='$mata_kuliah_id'"
);

if(mysqli_num_rows($cek) > 0){

    $query = mysqli_query(
        $koneksi,
        "UPDATE nilai SET
        tugas='$tugas',
        uts='$uts',
        uas='$uas',
        nilai_akhir='$nilai_akhir',
        grade='$grade'
        WHERE nim='$nim'
        AND mata_kuliah_id='$mata_kuliah_id'"
    );

}else{

    $query = mysqli_query(
        $koneksi,
        "INSERT INTO nilai(
            nim,
            mata_kuliah_id,
            tugas,
            uts,
            uas,
            nilai_akhir,
            grade,
            dosen_id
        ) VALUES(
            '$nim',
            '$mata_kuliah_id',
            '$tugas',
            '$uts',
            '$uas',
            '$nilai_akhir',
            '$grade',
            '$dosen_id'
        )"
    );
}

if($query){
    echo json_encode([
        "success"=>true,
        "message"=>"Nilai berhasil disimpan"
    ]);
}else{
    echo json_encode([
        "success"=>false,
        "message"=>mysqli_error($koneksi)
    ]);
}
?>