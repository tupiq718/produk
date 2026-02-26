class Produk {
  int? id;
  String? namaProduk;
  String? deskripsi;
  int? harga;
  int? stok;
  String? gambar; // Tambahkan ini

  Produk({this.id, this.namaProduk, this.deskripsi, this.harga, this.stok, this.gambar});

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: int.parse(json['id'].toString()),
      namaProduk: json['nama_produk'],
      deskripsi: json['deskripsi'],
      harga: int.parse(json['harga'].toString()),
      stok: int.parse(json['stok'].toString()),
      gambar: json['gambar'], // Tambahkan ini
    );
  } 
  Map<String, dynamic> toJson() => {
        "id": id,
        "nama_produk": namaProduk,
        "deskripsi": deskripsi,
        "harga": harga,
        "stok": stok,
      };
}