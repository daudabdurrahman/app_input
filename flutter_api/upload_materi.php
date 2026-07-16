<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$perkuliahan_id = $_POST['perkuliahan_id'];

if(!isset($_FILES['file'])){
    echo json_encode([
        "success"=>false,
        "message"=>"File tidak ditemukan"
    ]);
    exit;
}

$file = $_FILES['file']['name'];
$tmp  = $_FILES['file']['tmp_name'];

$namaFile = time()."_".$file;

if(move_uploaded_file($tmp,"uploads/".$namaFile)){

    mysqli_query($koneksi,"
        UPDATE perkuliahan
        SET file_materi='$namaFile'
        WHERE id='$perkuliahan_id'
    ");

    echo json_encode([
        "success"=>true,
        "file"=>$namaFile
    ]);

}else{

    echo json_encode([
        "success"=>false,
        "message"=>"Upload gagal"
    ]);

}
?>