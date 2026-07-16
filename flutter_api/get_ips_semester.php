<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_GET['nim'];

$query = mysqli_query(
    $koneksi,
    "SELECT
        nilai.grade,
        mata_kuliah.sks,
        mata_kuliah.semester
    FROM nilai
    JOIN mata_kuliah
        ON mata_kuliah.id = nilai.mata_kuliah_id
    WHERE nilai.nim='$nim'
    ORDER BY mata_kuliah.semester ASC"
);

$dataSemester = [];

while($row = mysqli_fetch_assoc($query)){

    switch($row['grade']){
        case 'A':
            $bobot = 4;
            break;
        case 'B':
            $bobot = 3;
            break;
        case 'C':
            $bobot = 2;
            break;
        case 'D':
            $bobot = 1;
            break;
        default:
            $bobot = 0;
    }

    $semester = $row['semester'];

    if(!isset($dataSemester[$semester])){
        $dataSemester[$semester] = [
            "total_bobot" => 0,
            "total_sks" => 0
        ];
    }

    $dataSemester[$semester]["total_bobot"] +=
        ($bobot * $row['sks']);

    $dataSemester[$semester]["total_sks"] +=
        $row['sks'];
}

$hasil = [];

foreach($dataSemester as $semester => $nilai){

    $ips = 0;

    if($nilai['total_sks'] > 0){
        $ips =
            $nilai['total_bobot'] /
            $nilai['total_sks'];
    }

    $hasil[] = [
        "semester" => $semester,
        "ips" => round($ips,2),
        "total_sks" => $nilai['total_sks']
    ];
}

echo json_encode($hasil);
?>