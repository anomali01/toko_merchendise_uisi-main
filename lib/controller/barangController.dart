import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class BarangController {
  
  // Fetch data dari SharedPreferences (untuk web) atau API
  Future<String> fecthData(String cariBarang) async {
    try {
      // Coba API dulu
      final response = await http.post(
        Uri.parse("http://10.202.0.211/api_toko_hmif/getBarang.php"),
        body: {"cari": cariBarang}
      ).timeout(Duration(seconds: 3));
      
      if (response.statusCode == 200) {
        return response.body;
      }
    } catch (e) {
      print("API fetch failed: $e");
    }
    
    // Fallback ke data lokal
    return await fetchLocalData(cariBarang);
  }

  Future<String> fetchLocalData(String cariBarang) async {
    final pref = await SharedPreferences.getInstance();
    String? barangJson = pref.getString("barang_list");
    
    if (barangJson == null) {
      // Return sample data if no data exists
      List<Map<String, dynamic>> sampleData = [
        {
          "id": 1,
          "nama": "Kaos UISI Logo",
          "harga": "75000",
          "deskripsi": "Kaos dengan logo UISI berkualitas tinggi",
          "kategori": "Pakaian"
        },
        {
          "id": 2,
          "nama": "Tumbler UISI",
          "harga": "50000",
          "deskripsi": "Tumbler stainless dengan logo UISI",
          "kategori": "Aksesoris"
        },
        {
          "id": 3,
          "nama": "Topi UISI",
          "harga": "35000",
          "deskripsi": "Topi baseball dengan bordir UISI",
          "kategori": "Aksesoris"
        }
      ];
      
      // Save sample data
      await pref.setString("barang_list", jsonEncode(sampleData));
      return jsonEncode({"data": sampleData});
    }
    
    List<dynamic> barangList = jsonDecode(barangJson);
    
    // Filter by search term if provided
    if (cariBarang.isNotEmpty) {
      barangList = barangList.where((item) {
        String nama = item['nama'].toString().toLowerCase();
        String kategori = item['kategori'].toString().toLowerCase();
        String search = cariBarang.toLowerCase();
        return nama.contains(search) || kategori.contains(search);
      }).toList();
    }
    
    return jsonEncode({"data": barangList});
  }

  Future<String> tambahBarang(
    String namaBarang,
    double harga,
    int stok,
    String deskripsi,
    String kategori,
  ) async {
    try {
      final pref = await SharedPreferences.getInstance();
      String? barangJson = pref.getString("barang_list");
      List<dynamic> barangList = barangJson != null ? jsonDecode(barangJson) : [];
      
      // Create new item
      int newId = barangList.length + 1;
      Map<String, dynamic> newBarang = {
        "id": newId,
        "nama": namaBarang,
        "harga": harga.toString(),
        "stok": stok,
        "deskripsi": deskripsi,
        "kategori": kategori
      };
      
      barangList.add(newBarang);
      
      // Save back to SharedPreferences
      await pref.setString("barang_list", jsonEncode(barangList));
      
      return jsonEncode({"status": "success", "message": "Barang berhasil ditambahkan"});
    } catch (e) {
      return jsonEncode({"status": "error", "message": "Gagal menambah barang: $e"});
    }
  }

  Future<String> hapusBarang(int id) async {
    try {
      final pref = await SharedPreferences.getInstance();
      String? barangJson = pref.getString("barang_list");
      
      if (barangJson == null) {
        return jsonEncode({"status": "error", "message": "Data tidak ditemukan"});
      }
      
      List<dynamic> barangList = jsonDecode(barangJson);
      barangList.removeWhere((item) => item['id'] == id);
      
      await pref.setString("barang_list", jsonEncode(barangList));
      
      return jsonEncode({"status": "success", "message": "Barang berhasil dihapus"});
    } catch (e) {
      return jsonEncode({"status": "error", "message": "Gagal menghapus barang: $e"});
    }
  }
}