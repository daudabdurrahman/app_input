<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$nim = $_GET['nim'];

$query = mysqli_query($koneksi,"
SELECT
    nilai.grade,
    mata_kuliah.sks
FROM nilai
JOIN mata_kuliah
ON mata_kuliah.id = nilai.mata_kuliah_id
WHERE nilai.nim='$nim'
");

$totalBobot = 0;
$totalSks = 0;

while($row=mysqli_fetch_assoc($query)){

    switch($row['grade']){
        case 'A':
            $bobot=4;
            break;
        case 'B':
            $bobot=3;
            break;
        case 'C':
            $bobot=2;
            break;
        case 'D':
            $bobot=1;
            break;
        default:
            $bobot=0;
    }

    $totalBobot += ($bobot * $row['sks']);
    $totalSks += $row['sks'];
}

$ipk = 0;

if($totalSks>0){
    $ipk = $totalBobot / $totalSks;
}

echo json_encode([
    "ipk"=>round($ipk,2),
    "total_sks"=>$totalSks
]);