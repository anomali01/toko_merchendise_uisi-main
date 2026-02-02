import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:toko_merchandise/controller/barangController.dart';
import 'package:toko_merchandise/models/barang.dart';
import 'package:toko_merchandise/views/addBarang.dart';

class HalamanBarang extends StatefulWidget {
  const HalamanBarang({super.key});

  @override
  State<HalamanBarang> createState() => _HalamanBarangState();
}

class _HalamanBarangState extends State<HalamanBarang> {
  BarangController barangController = BarangController();
  List<Barang> listBarang = [];
  String cariBarang = "";
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    bacaData("");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Daftar Barang", style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HalamanTambahBarang())
          );
          if (result == true) {
            bacaData(cariBarang);
          }
        },
        icon: Icon(Icons.add),
        label: Text("Tambah"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Cari barang...",
                prefixIcon: Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() {
                          cariBarang = "";
                        });
                        bacaData("");
                      },
                    )
                  : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              onSubmitted: (value) {
                setState(() {
                  cariBarang = value;
                });
                bacaData(cariBarang);
              },
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          
          // Stats
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.inventory_2, size: 18, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(
                  "${listBarang.length} barang ditemukan",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          
          // List Barang
          Expanded(
            child: isLoading 
              ? Center(child: CircularProgressIndicator())
              : listBarang.isEmpty
                ? _emptyState()
                : _daftarBarang(),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text(
            "Belum ada barang",
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            "Tekan tombol + untuk menambah barang",
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  void bacaData(String cariBarang) async {
    setState(() {
      isLoading = true;
    });
    
    try {
      String data = await barangController.fecthData(cariBarang);
      listBarang.clear();
      Map json = jsonDecode(data);
      
      if (json['data'] != null) {
        for (var item in json['data']) {
          listBarang.add(Barang.fromJson(item));
        }
      }
    } catch (e) {
      print("Error loading data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget _daftarBarang() {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: listBarang.length,
      itemBuilder: (BuildContext context, int index) {
        final barang = listBarang[index];
        return Card(
          elevation: 2,
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.shopping_bag,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(
              barang.nama,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  barang.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    barang.kategori,
                    style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                  ),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Rp ${_formatHarga(barang.harga)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green[700],
                  ),
                ),
                SizedBox(height: 4),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                  onPressed: () => _hapusBarang(barang.id),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  String _formatHarga(double harga) {
    String str = harga.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      count++;
      result = str[i] + result;
      if (count % 3 == 0 && i != 0) {
        result = '.' + result;
      }
    }
    return result;
  }

  void _hapusBarang(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Konfirmasi"),
        content: Text("Apakah Anda yakin ingin menghapus barang ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      String response = await barangController.hapusBarang(id);
      Map<String, dynamic> result = jsonDecode(response);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['status'] == 'success' ? Colors.green : Colors.red,
        )
      );
      
      if (result['status'] == 'success') {
        bacaData(cariBarang);
      }
    }
  }
}