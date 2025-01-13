import 'dart:convert';
import 'package:cal_counting/screen/mainscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:barcode_scan2/barcode_scan2.dart'; // เปลี่ยนมาใช้ barcode_scan2
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;

class Scanscreen extends StatefulWidget {
  final String userEmail;
  const Scanscreen({super.key, required this.userEmail});

  @override
  State<Scanscreen> createState() => _ScanscreenState();
}

class _ScanscreenState extends State<Scanscreen> {
  String barcode = '';
  Map<String, dynamic>? product;
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  final CollectionReference _Foodmacro =
      FirebaseFirestore.instance.collection("Foodmacro");

  Future<void> scanBarcode() async {
    try {
      var scanResult =
          await BarcodeScanner.scan(); // ใช้ BarcodeScanner จาก barcode_scan2
      if (scanResult.rawContent.isNotEmpty) {
        setState(() {
          barcode = scanResult.rawContent; // ดึงค่าบาร์โค้ดจาก scanResult
        });
        await fetchProductDetails(barcode);
      }
    } catch (e) {
      print('Error scanning barcode: $e');
    }
  }

  Future<void> fetchProductDetails(String barcode) async {
    final url = Uri.parse(
        'https://world.openfoodfacts.org/api/v0/product/$barcode.json');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        product = data['product'];
      });
    } else {
      setState(() {
        product = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text("Scan Barcode อาหาร",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade800, Colors.blue.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: scanBarcode, // ใช้ฟังก์ชัน scanBarcode
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                        vertical: 18, horizontal: 50),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  icon: const Icon(Icons.qr_code_scanner,
                      color: Colors.white, size: 30),
                  label: const Text("Scan Barcode",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (barcode.isEmpty)
              Text(barcode,
                  style: const TextStyle(fontSize: 16, color: Colors.grey)),
            if (product != null) ...[
              const SizedBox(height: 20),
              if (product!['image_url'] != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    product!['image_url'],
                    height: 180,
                    width: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 20),
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Name: ${product!['product_name'] ?? 'N/A'}",
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                          "Carbohydrates: ${product!['nutriments']['carbohydrates_serving'] ?? '0'} g",
                          style: const TextStyle(fontSize: 16)),
                      Text(
                          "Proteins: ${product!['nutriments']['proteins_serving'] ?? '0'} g",
                          style: const TextStyle(fontSize: 16)),
                      Text(
                          "Fats: ${product!['nutriments']['fat_serving'] ?? '0'} g",
                          style: const TextStyle(fontSize: 16)),
                      Text(
                          "Calories: ${product!['nutriments']['energy-kcal_serving'] ?? '0'} kcal",
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ] else if (barcode.isNotEmpty)
              const Text("No product found for this barcode.",
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton.icon(
          onPressed: () async {
            DateTime date = DateTime.now();
            String formattedDate =
                "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
            var Proname = product!['product_name'];
            var Procarb =
                product!['nutriments']['carbohydrates_serving'] ?? '0';
            var ProProtein = product!['nutriments']['proteins_serving'] ?? '0';
            var ProFat = product!['nutriments']['fat_serving'] ?? '0';
            var ProCal = product!['nutriments']['energy-kcal_serving'] ?? '0';

            try {
              await _Foodmacro.add({
                "userEmail": widget.userEmail,
                "Foodname": Proname,
                "Protien": ProProtein,
                "Carboheidrate": Procarb,
                "Fat": ProFat,
                "Calorie": ProCal,
                "Date": formattedDate,
              });
              Fluttertoast.showToast(
                msg: "บันทึกข้อมูลสำเร็จ",
                gravity: ToastGravity.BOTTOM,
              );
              product = null;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Mainscreen(userEmail: widget.userEmail),
                ),
              );
            } catch (e) {
              Fluttertoast.showToast(
                msg: "เกิดข้อผิดพลาด: $e",
                gravity: ToastGravity.CENTER,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          icon: const Icon(Icons.save_alt, color: Colors.white),
          label: const Text("บันทึกข้อมูลอาหาร",
              style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}