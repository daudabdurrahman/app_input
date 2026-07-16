<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include "koneksi.php";

$id = isset($_POST['id']) ? $_POST['id'] : '';

if($id == ''){
    echo json_encode([
        "success"=>false,
        "message"=>"ID kosong",
        "post"=>$_POST
    ]);
    exit;
}

$image = $_FILES['image']['name'];
$tmp = $_FILES['image']['tmp_name'];

$namaFile = time()."_".$image;

move_uploaded_file(
    $tmp,
    "uploads/".$namaFile
);

$query = mysqli_query(
    $koneksi,
    "UPDATE keuangan
    SET
        bukti_pembayaran='$namaFile',
        status='menunggu_verifikasi',
        tanggal_upload=NOW()
    WHERE id='$id'"
);

if($query){
    echo json_encode([
        "success"=>true
    ]);
}else{
    echo json_encode([
        "success"=>false,
        "message"=>mysqli_error($koneksi)
    ]);
}
?>