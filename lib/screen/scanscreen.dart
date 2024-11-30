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
  String barcode = '';
  Map<String, dynamic>? product;
  String _scanBarcodeResult = "ผลลัพธ์ที่สแกนจะแสดงตรงนี้";
  Future<void> Scanbarcode() async {
    try {
      final scanBarcode = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666',
        'Cancel',
        true,
        ScanMode.BARCODE,
      );
      if (scanBarcode != '-1') {
        setState(() {
          barcode = scanBarcode;
        });
        await fetchProductDetails(barcode);
      }
    } catch (e) {
      print('Error scanning barcode:$e');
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
        title: Text("sigma"),
      ),
      body: Column(
        children: [
          SizedBox(
            child: ElevatedButton(onPressed: Scanbarcode, child: Text("Scan")),
          ),
          SizedBox(
            height: 20,
          ),
          if (barcode.isEmpty) Text("Scanbarcode : $barcode"),
          if (product != null) ...[
            SizedBox(
              height: 20,
            ),
            if (product!['image_url'] != null)
              Image.network(
                product!['image_url'],
                height: 150,
                fit: BoxFit.cover,
              ),
            SizedBox(
              height: 10,
            ),
            Text("Name : ${product!['product_name'] ?? 'N/A'}"),
            Text(
                "Carbohydrates: ${product!['nutriments']['carbohydrates_100g'] ?? 'N/A'} g"),
            Text(
                "Proteins: ${product!['nutriments']['proteins_100g'] ?? 'N/A'} g"),
            Text("Fats: ${product!['nutriments']['fat_100g'] ?? 'N/A'} g"),
            Text(
                "Calories: ${product!['nutriments']['energy-kcal_100g'] ?? 'N/A'} kcal"),
          ] else if (barcode.isNotEmpty)
            Text("No product found for this barcode."),
        ],
      ),
    );
  }
}
