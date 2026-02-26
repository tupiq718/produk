<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}
include 'koneksi.php';

$nama      = isset($_POST['nama_produk']) ? $_POST['nama_produk'] : null;
$deskripsi = isset($_POST['deskripsi']) ? $_POST['deskripsi'] : null;
$harga     = isset($_POST['harga']) ? $_POST['harga'] : null;
$stok      = isset($_POST['stok']) ? $_POST['stok'] : null;
$nama_gambar = null;

try {
    if ($nama && $harga && $stok) {
        // Proses Upload Gambar
        if (isset($_FILES['gambar']['name']) && $_FILES['gambar']['name'] != '') {
            $ekstensi_diperbolehkan = array('png', 'jpg', 'jpeg', 'webp');
            $nama_file = $_FILES['gambar']['name'];
            $x = explode('.', $nama_file);
            $ekstensi = strtolower(end($x));
            $tmp_file = $_FILES['gambar']['tmp_name'];

            if (in_array($ekstensi, $ekstensi_diperbolehkan) === true) {
                $nama_gambar = uniqid() . '.' . $ekstensi; // Nama unik agar tidak bentrok
                move_uploaded_file($tmp_file, 'uploads/' . $nama_gambar);
            }
        }

        $sql = "INSERT INTO produk (nama_produk, deskripsi, harga, stok, gambar) 
                VALUES (:nama, :deskripsi, :harga, :stok, :gambar)";
        $stmt = $koneksdb->prepare($sql);
        $stmt->execute([
            ':nama'      => $nama,
            ':deskripsi' => $deskripsi,
            ':harga'     => $harga,
            ':stok'      => $stok,
            ':gambar'    => $nama_gambar
        ]);

        echo json_encode(["status" => "berhasil", "pesan" => "Produk $nama berhasil ditambahkan!"]);
    } else {
        echo json_encode(["status" => "gagal", "pesan" => "Nama, harga, dan stok wajib diisi!"]);
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "pesan" => $e->getMessage()]);
}
?>