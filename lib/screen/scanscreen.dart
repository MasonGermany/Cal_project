import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

class Scanscreen extends StatefulWidget {
  const Scanscreen({super.key});

  @override
  State<Scanscreen> createState() => _ScanscreenState();
}

class _ScanscreenState extends State<Scanscreen> {
  // ตัวแปรเก็บผลลัพธ์จากการสแกนและข้อมูลสินค้า
  String barcode = ''; // เก็บผลลัพธ์บาร์โค้ดที่สแกน
  Map<String, dynamic>? product; // เก็บข้อมูลสินค้าที่ได้จาก API
  String _scanBarcodeResult =
      "ผลลัพธ์ที่สแกนจะแสดงตรงนี้"; // ข้อความแสดงผลลัพธ์เริ่มต้น

  // ฟังก์ชันสำหรับสแกนบาร์โค้ด
  Future<void> Scanbarcode() async {
    try {
      // เรียกใช้ FlutterBarcodeScanner เพื่อสแกนบาร์โค้ด
      final scanBarcode = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666', // สีของหน้าต่างสแกน
        'Cancel', // ปุ่มยกเลิก
        true, // เปิดใช้งานแฟลช
        ScanMode.BARCODE, // โหมดสแกน
      );
      if (scanBarcode != '-1') {
        // ตรวจสอบว่าสแกนสำเร็จหรือไม่
        setState(() {
          barcode = scanBarcode; // เก็บค่าในตัวแปร barcode
        });
        await fetchProductDetails(barcode); // เรียกฟังก์ชันเพื่อดึงข้อมูลสินค้า
      }
    } catch (e) {
      print('Error scanning barcode:$e'); // จัดการข้อผิดพลาด
    }
  }

  // ฟังก์ชันดึงข้อมูลสินค้า
  Future<void> fetchProductDetails(String barcode) async {
    // URL API สำหรับค้นหาข้อมูลสินค้าด้วยบาร์โค้ด
    final url = Uri.parse(
        'https://world.openfoodfacts.org/api/v0/product/$barcode.json');
    final response = await http.get(url); // เรียกใช้ HTTP GET
    if (response.statusCode == 200) {
      // ตรวจสอบสถานะการตอบกลับ
      final data = json.decode(response.body); // แปลง JSON เป็น Map
      setState(() {
        product = data['product']; // เก็บข้อมูลสินค้าในตัวแปร product
      });
    } else {
      setState(() {
        product = null; // หากไม่มีข้อมูล ให้ตั้งค่าเป็น null
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true, // จัดตำแหน่ง Title ให้อยู่กึ่งกลาง
        automaticallyImplyLeading: false, // ซ่อนปุ่มย้อนกลับ
        title: Text(
          "Scanbarcode อาหาร",
          style: TextStyle(color: Colors.white), // ตั้งค่าข้อความ Title
        ),
        backgroundColor: Colors.blue, // ตั้งค่าสี AppBar
      ),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              SizedBox(
                child: ElevatedButton(
                  onPressed:
                      Scanbarcode, // เมื่อกดปุ่มเรียกใช้ฟังก์ชัน Scanbarcode
                  child: Text("Scan"),
                ),
              ),
              SizedBox(height: 20), // ระยะห่างระหว่างปุ่มกับข้อความ
              if (barcode.isEmpty)
                Text("Scanbarcode : $barcode"), // แสดงผลลัพธ์บาร์โค้ด
              if (product != null) ...[
                // หากมีข้อมูลสินค้า
                SizedBox(height: 20),
                if (product!['image_url'] != null) // หากมี URL รูปภาพ
                  Image.network(
                    product!['image_url'], // แสดงรูปสินค้า
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(100),
                  decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 0, 140, 255)),
                  child: Column(
                    children: [
                      Text(
                          "Name : ${product!['product_name'] ?? 'N/A'}"), // ชื่อสินค้า
                      Text(
                          "Carbohydrates: ${product!['nutriments']['carbohydrates_serving'] ?? 'N/A'} g"), // คาร์โบไฮเดรต
                      Text(
                          "Proteins: ${product!['nutriments']['proteins_serving'] ?? 'N/A'} g"), // โปรตีน
                      Text(
                          "Fats: ${product!['nutriments']['fat_serving'] ?? 'N/A'} g"), // ไขมัน
                      Text(
                          "Calories: ${product!['nutriments']['energy-kcal_serving'] ?? 'N/A'} kcal"),
                    ],
                  ),
                ), // พลังงาน
              ] else if (barcode.isNotEmpty) // หากไม่มีข้อมูลสินค้า
                Text("No product found for this barcode."),
            ],
          ),
        ],
      ),
    );
  }
}
