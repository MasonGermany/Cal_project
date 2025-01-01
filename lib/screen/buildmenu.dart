import 'package:cal_counting/screen/ingredientcard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';

class Buildmenu extends StatefulWidget {
  final String userEmail;
  final double? Ingprotien;
  final String? Ingname;
  final double? Ingcalorie;
  final double? Ingcarb;
  final double? Ingfat;

  const Buildmenu({super.key, this.Ingprotien, this.Ingname, this.Ingcalorie, this.Ingcarb, this.Ingfat, required this.userEmail});

  @override
  State<Buildmenu> createState() => _BuildmenuState();
}

class _BuildmenuState extends State<Buildmenu> {
  final formkey = GlobalKey<FormState>();
  late TextEditingController Protien;
  late TextEditingController Carbo;
  late TextEditingController Fat;
  late TextEditingController name;
  late TextEditingController cal;

  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  final CollectionReference _Macro = FirebaseFirestore.instance.collection("Foodmacro");
  final CollectionReference _UseIngredient = FirebaseFirestore.instance.collection("UseIngredient");

  @override
  void initState() {
    super.initState();
    Protien = TextEditingController();
    Carbo = TextEditingController();
    Fat = TextEditingController();
    name = TextEditingController(text: widget.Ingname ?? "");
    cal = TextEditingController();
  }

  @override
  void dispose() {
    Protien.dispose();
    Carbo.dispose();
    Fat.dispose();
    name.dispose();
    cal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("สร้างเมนูอาหารของคุณ", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 13, 104, 61), // ใช้สีฟ้าสดใส
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _UseIngredient.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> ingresnapshot) {
          if (!ingresnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;

          for (var doc in ingresnapshot.data!.docs) {
            totalCalories += doc["Ingcalorie"] ?? 0;
            totalProtein += doc["Ingprotein"] ?? 0;
            totalCarbs += doc["Ingcarb"] ?? 0;
            totalFat += doc["Ingfat"] ?? 0;
          }

          cal.text = totalCalories.toString();
          Protien.text = totalProtein.toString();
          Carbo.text = totalCarbs.toString();
          Fat.text = totalFat.toString();

return Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20), // เพิ่มระยะห่างจากขอบ
  child: SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("เมนูของคุณ", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 120, 146, 124))),
        const SizedBox(height: 25), // เพิ่มระยะห่างระหว่างข้อความกับช่องกรอกข้อมูล
        _buildInputField("ชื่อเมนู", name),
        const SizedBox(height: 20), // เพิ่มระยะห่าง
        const Text("โภชนาการ(กรัม)", style: TextStyle(fontSize: 22, color: Color.fromARGB(255, 96, 139, 103))),
        const SizedBox(height: 15), // เพิ่มระยะห่าง
        _buildInputRow("โปรตีน", Protien, "ไขมัน", Fat),
        const SizedBox(height: 15), // เพิ่มระยะห่าง
        _buildInputRow("คาร์โบไฮเดรต", Carbo, "", null),
        const SizedBox(height: 20), // เพิ่มระยะห่าง
        _buildInputField("ปริมาณแคลอรี่", cal),
        const SizedBox(height: 30), // เพิ่มระยะห่างก่อนปุ่ม
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                if (formkey.currentState!.validate()) {
                  await _Macro.add({
                    "userEmail": widget.userEmail,
                    "Foodname": name.text,
                    "Protien": Protien.text,
                    "Fat": Fat.text,
                    "Carboheidrate": Carbo.text,
                    "Calorie": cal.text
                  });
                  Fluttertoast.showToast(msg: "สร้างเมนูสำเร็จ");
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 13, 104, 61),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("สร้างเมนูนี้", style: TextStyle(fontSize: 20, color: Colors.white)),
            ),
            const SizedBox(width: 20), // เพิ่มระยะห่างระหว่างปุ่ม
            IconButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Ingredientcard(menuName: name.text)),
                );
                if (result != null && result is String) {
                  setState(() {
                    name.text = result;
                  });
                }
              },
              icon: const Icon(Icons.add_circle, size: 30, color: Color.fromARGB(255, 13, 104, 61)),
            ),
          ],
        ),
      ],
    ),
  ),
);

        },
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 227, 231, 229), // เพิ่มพื้นหลังสีอ่อน
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromARGB(255, 9, 77, 30)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color.fromARGB(255, 14, 87, 49), width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      keyboardType: TextInputType.number,
      validator: (value) => value!.isEmpty ? 'กรุณากรอกข้อมูล' : null,
    );
  }

  Widget _buildInputRow(String label1, TextEditingController controller1, String label2, TextEditingController? controller2) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: _buildInputField(label1, controller1)),
        const SizedBox(width: 20), // เพิ่มช่องว่างระหว่างสองช่องกรอกข้อมูล
        controller2 != null ? Expanded(child: _buildInputField(label2, controller2)) : Container(),
      ],
    );
  }
}
