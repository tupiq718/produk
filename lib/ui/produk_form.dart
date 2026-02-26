import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data'; 
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../models/api.dart';
import '../models/produk.dart';

class ProdukForm extends StatefulWidget {
  final Produk? produk;
  const ProdukForm({super.key, this.produk});

  @override
  State<ProdukForm> createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _formKey = GlobalKey<FormState>();
  
  TextEditingController namaController = TextEditingController();
  TextEditingController deskripsiController = TextEditingController();
  TextEditingController hargaController = TextEditingController();
  TextEditingController stokController = TextEditingController();

  File? _imageFile; // Untuk Mobile
  Uint8List? _webImage; // Untuk Web
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.produk != null) {
      namaController.text = widget.produk!.namaProduk ?? "";
      deskripsiController.text = widget.produk!.deskripsi ?? "";
      hargaController.text = widget.produk!.harga.toString();
      stokController.text = widget.produk!.stok.toString();
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      if (kIsWeb) {
        // Baca sebagai bytes jika di Web
        var f = await pickedFile.readAsBytes();
        setState(() {
          _webImage = f;
          _imageFile = File(pickedFile.path); 
        });
      } else {
        // Gunakan path file jika di Mobile
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    }
  }

  InputDecoration customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label, prefixIcon: Icon(icon, color: Colors.indigo),
      filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.indigo, width: 2)),
    );
  }

Future<bool> simpanProduk() async {
  String url = (widget.produk == null) ? BaseUrl.tambah : BaseUrl.edit;
  var request = http.MultipartRequest('POST', Uri.parse(url));
  
  request.fields['nama_produk'] = namaController.text;
  request.fields['deskripsi'] = deskripsiController.text;
  request.fields['harga'] = hargaController.text;
  request.fields['stok'] = stokController.text;

  if (widget.produk != null) {
    request.fields['id'] = widget.produk!.id.toString();
  }

  if (_webImage != null) {
    // Tambahkan filename yang jelas agar PHP $_FILES['gambar']['name'] tidak kosong
    var pic = http.MultipartFile.fromBytes(
      'gambar', 
      _webImage!, 
      filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg'
    );
    request.files.add(pic);
  } else if (_imageFile != null) {
    var pic = await http.MultipartFile.fromPath('gambar', _imageFile!.path);
    request.files.add(pic);
  }

  var response = await request.send();
  return response.statusCode == 200;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.produk == null ? "Tambah Produk" : "Edit Produk", style: const TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.indigo, Colors.blueAccent])),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.indigo, width: 2),
                  ),
                  child: (_imageFile != null || _webImage != null)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: kIsWeb 
                            ? Image.memory(_webImage!, fit: BoxFit.cover)
                            : Image.file(_imageFile!, fit: BoxFit.cover),
                        )
                      : (widget.produk?.gambar != null && widget.produk!.gambar!.isNotEmpty)
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.network("${BaseUrl.imageUrl}${widget.produk!.gambar}", fit: BoxFit.cover),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 50, color: Colors.indigo),
                                Text("Pilih Gambar"),
                              ],
                            ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            TextFormField(controller: namaController, decoration: customInputDecoration("Nama Produk", Icons.shopping_bag_outlined)),
            const SizedBox(height: 15),
            TextFormField(controller: deskripsiController, maxLines: 3, decoration: customInputDecoration("Deskripsi", Icons.description_outlined)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: TextFormField(controller: hargaController, keyboardType: TextInputType.number, decoration: customInputDecoration("Harga", Icons.payments_outlined))),
                const SizedBox(width: 15),
                Expanded(child: TextFormField(controller: stokController, keyboardType: TextInputType.number, decoration: customInputDecoration("Stok", Icons.inventory_2_outlined))),
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    simpanProduk().then((value) {
                      if (value && mounted) {
                        Navigator.pop(context, true);
                      }
                    });
                  }
                },
                child: const Text("Simpan Data", style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}