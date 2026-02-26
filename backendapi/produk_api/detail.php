<?php
include 'koneksi.php';
$id = isset($_GET['id']) ? $_GET['id'] : null;

try {
    if ($id) {
        $query = $koneksdb->prepare("SELECT * FROM produk WHERE id = :id");
        $query->execute([':id' => $id]);
        
        $data = $query->fetch(PDO::FETCH_ASSOC);

        if ($data) {
            echo json_encode($data);
        } else {
            echo json_encode(["status" => "gagal", "pesan" => "Produk tidak ditemukan"]);
        }
    } else {
        echo json_encode(["status" => "gagal", "pesan" => "ID tidak disertakan"]);
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "pesan" => $e->getMessage()]);
}
?>