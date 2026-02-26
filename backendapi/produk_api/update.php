<?php
include 'koneksi.php';

$id        = isset($_POST['id']) ? $_POST['id'] : null;
$nama      = isset($_POST['nama_produk']) ? $_POST['nama_produk'] : null;
$deskripsi = isset($_POST['deskripsi']) ? $_POST['deskripsi'] : null;
$harga     = isset($_POST['harga']) ? $_POST['harga'] : null;
$stok      = isset($_POST['stok']) ? $_POST['stok'] : null;

try {
    if ($id && $nama && $harga && $stok) {
        // Cek apakah ada file gambar baru yang diupload
        if (isset($_FILES['gambar']['name']) && $_FILES['gambar']['name'] != '') {
            $ekstensi_diperbolehkan = array('png', 'jpg', 'jpeg', 'webp');
            $nama_file = $_FILES['gambar']['name'];
            $x = explode('.', $nama_file);
            $ekstensi = strtolower(end($x));
            $tmp_file = $_FILES['gambar']['tmp_name'];

            if (in_array($ekstensi, $ekstensi_diperbolehkan) === true) {
                // Ambil data gambar lama untuk dihapus
                $q_gambar = $koneksdb->prepare("SELECT gambar FROM produk WHERE id = :id");
                $q_gambar->execute([':id' => $id]);
                $dt_gambar = $q_gambar->fetch(PDO::FETCH_ASSOC);
                if ($dt_gambar && $dt_gambar['gambar']) {
                    $file_lama = 'uploads/' . $dt_gambar['gambar'];
                    if (file_exists($file_lama)) {
                        unlink($file_lama); // Hapus file lama
                    }
                }

                $nama_gambar = uniqid() . '.' . $ekstensi;
                move_uploaded_file($tmp_file, 'uploads/' . $nama_gambar);

                $sql = "UPDATE produk SET nama_produk=:nama, deskripsi=:deskripsi, harga=:harga, stok=:stok, gambar=:gambar WHERE id=:id";
                $stmt = $koneksdb->prepare($sql);
                $stmt->execute([':id' => $id, ':nama' => $nama, ':deskripsi' => $deskripsi, ':harga' => $harga, ':stok' => $stok, ':gambar' => $nama_gambar]);
            }
        } else {
            // Update tanpa mengubah gambar
            $sql = "UPDATE produk SET nama_produk=:nama, deskripsi=:deskripsi, harga=:harga, stok=:stok WHERE id=:id";
            $stmt = $koneksdb->prepare($sql);
            $stmt->execute([':id' => $id, ':nama' => $nama, ':deskripsi' => $deskripsi, ':harga' => $harga, ':stok' => $stok]);
        }
        echo json_encode(["status" => "berhasil", "pesan"  => "Produk berhasil diupdate!"]);
    } else {
        echo json_encode(["status" => "gagal", "pesan"  => "Data tidak lengkap!"]);
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "pesan" => $e->getMessage()]);
}
?>