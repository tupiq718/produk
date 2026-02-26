import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'produk_detail.dart';
import 'produk_form.dart';
import '../models/api.dart';
import '../models/produk.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({super.key});

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  // Fungsi untuk mengambil data dari API
  Future<List<Produk>> getProduk() async {
    try {
      // Pastikan BaseUrl.lihat mengarah ke list.php Anda
      final response = await http.get(Uri.parse(BaseUrl.lihat));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Produk.fromJson(data)).toList();
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Katalog Produk',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Produk>>(
        future: getProduk(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Produk produk = snapshot.data![index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    leading: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            (produk.gambar != null && produk.gambar!.isNotEmpty)
                            ? Image.network(
                                "${BaseUrl.imageUrl}${produk.gambar}",
                                fit: BoxFit.cover,
                                // Tambahkan ini untuk memantau error di console
                                errorBuilder: (context, error, stackTrace) {
                                  print("Error Load Gambar: $error");
                                  return const Icon(
                                    Icons.broken_image,
                                    color: Colors.red,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.inventory_2_rounded,
                                color: Colors.indigo,
                              ),
                      ),
                    ),
                    title: Text(
                      produk.namaProduk ?? "Tanpa Nama",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          "Rp ${produk.harga}",
                          style: const TextStyle(
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Stok: ${produk.stok} unit",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProdukDetail(produk: produk),
                        ),
                      ).then((value) {
                        // Refresh data setelah kembali dari detail/edit
                        if (value == true) setState(() {});
                      });
                    },
                  ),
                );
              },
            );
          } else if (snapshot.hasData && snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open, size: 80, color: Colors.grey[400]),
                  const Text(
                    "Belum ada produk nih!",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProdukForm()),
          ).then((value) {
            // Refresh data setelah menambah produk baru
            if (value == true) setState(() {});
          });
        },
        label: const Text("Tambah", style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
