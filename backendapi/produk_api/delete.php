<?php
include 'koneksi.php';

$id = isset($_POST['id']) ? $_POST['id'] : null;

try {
    if ($id) {
        // Ambil nama gambar sebelum dihapus
        $q_gambar = $koneksdb->prepare("SELECT gambar FROM produk WHERE id = :id");
        $q_gambar->execute([':id' => $id]);
        $dt_gambar = $q_gambar->fetch(PDO::FETCH_ASSOC);

        // Hapus file gambar jika ada
        if ($dt_gambar && $dt_gambar['gambar']) {
            $file_path = 'uploads/' . $dt_gambar['gambar'];
            if (file_exists($file_path)) {
                unlink($file_path);
            }
        }

        // Hapus data dari database
        $sql = "DELETE FROM produk WHERE id = :id";
        $stmt = $koneksdb->prepare($sql);
        $stmt->execute([':id' => $id]);

        echo json_encode(["status" => "berhasil", "pesan" => "Produk berhasil dihapus!"]);
    } else {
        echo json_encode(["status" => "gagal", "pesan" => "ID tidak ditemukan."]);
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "pesan" => $e->getMessage()]);
}
?>