// นำเข้า package ที่จำเป็น
import 'package:cal_counting/screen/ingredientcard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

// สร้าง Widget สร้างเมนูอาหาร
class Buildmenu extends StatefulWidget {
  final String userEmail; // รับอีเมลของผู้ใช้จากภายนอก
  final double? Ingprotien; // โปรตีนของวัตถุดิบ
  final String? Ingname; // ชื่อวัตถุดิบ
  final double? Ingcalorie; // แคลอรี่ของวัตถุดิบ
  final double? Ingcarb; // คาร์โบไฮเดรตของวัตถุดิบ
  final double? Ingfat; // ไขมันของวัตถุดิบ

  const Buildmenu(
      {super.key,
      this.Ingprotien,
      this.Ingname,
      this.Ingcalorie,
      this.Ingcarb,
      this.Ingfat,
      required this.userEmail});

  @override
  State<Buildmenu> createState() => _BuildmenuState();
}

class _BuildmenuState extends State<Buildmenu> {
  // สร้าง key สำหรับ form validation
  final formkey = GlobalKey<FormState>(debugLabel: 'BuildmenuForm');

  // สร้าง controller สำหรับกรอกข้อมูล
  late TextEditingController Protien;
  late TextEditingController Carbo;
  late TextEditingController Fat;
  late TextEditingController name;
  late TextEditingController cal;

  // ตั้งค่าการเชื่อมต่อกับ Firebase
  final Future<FirebaseApp> firebase = Firebase.initializeApp();

  // การเข้าถึง collection ใน Firestore
  final CollectionReference _Macro =
      FirebaseFirestore.instance.collection("Foodmacro");
  final CollectionReference _UseIngredient =
      FirebaseFirestore.instance.collection("UseIngredient");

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
    // ปิดการใช้งาน controller เมื่อ widget ถูกทำลาย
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
      // AppBar ที่ใช้แสดงชื่อเมนู
      appBar: AppBar(
        title: const Text("สร้างเมนูอาหารของคุณ",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 13, 104, 61),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/FoodmenuBG.gif"),
                fit: BoxFit.cover, // ทำให้รูปเต็มหน้าจอ
              ),
            ),
          ),
          SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(),
              // ใช้ StreamBuilder สำหรับฟังการอัพเดตข้อมูลจาก Firestore
              child: StreamBuilder<QuerySnapshot>(
                stream: _UseIngredient.snapshots(),
                builder: (context, AsyncSnapshot<QuerySnapshot> ingresnapshot) {
                  if (!ingresnapshot.hasData) {
                    return const Center(
                        child:
                            CircularProgressIndicator()); // ถ้าไม่มีข้อมูลให้แสดง loader
                  }

                  Map<String, List<QueryDocumentSnapshot>> ingnameMap = {};

                  for (var doc in ingresnapshot.data!.docs) {
                    String Ingname = doc["Ingname"];
                    if (ingnameMap.containsKey(Ingname)) {
                      ingnameMap[Ingname]?.add(doc);
                    } else {
                      ingnameMap[Ingname] = [doc];
                    }
                  }

                  // แสดงข้อมูลที่มีชื่อซ้ำ
                  List<QueryDocumentSnapshot> filteredDocs =
                      ingresnapshot.data!.docs;

                  // คำนวณค่าทางโภชนาการทั้งหมด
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

                  // อัพเดตค่าทางโภชนาการที่คำนวณแล้ว
                  cal.text = totalCalories.toString();
                  Protien.text = totalProtein.toString();
                  Carbo.text = totalCarbs.toString();
                  Fat.text = totalFat.toString();

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("เมนูของคุณ",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 120, 146, 124))),
                        const SizedBox(height: 25),
                        // ใช้ฟอร์มสำหรับการกรอกข้อมูล
                        Form(
                            key: formkey,
                            child: Column(
                              children: [
                                _buildInputText("ชื่อเมนู", name),
                                const SizedBox(height: 20),
                                const Text("โภชนาการ(กรัม)",
                                    style: TextStyle(
                                        fontSize: 22,
                                        color:
                                            Color.fromARGB(255, 96, 139, 103))),
                                const SizedBox(height: 15),
                                _buildInputRow("โปรตีน", Protien, "ไขมัน", Fat),
                                const SizedBox(height: 15),
                                _buildInputRow("คาร์โบไฮเดรต", Carbo, "", null),
                                const SizedBox(height: 20),
                                _buildInputField("ปริมาณแคลอรี่", cal),
                              ],
                            )),
                        const SizedBox(height: 30),
                        // ปุ่มสำหรับการสร้างเมนู
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                if (formkey.currentState!.validate()) {
                                  // เพิ่มข้อมูลเมนูใหม่ลงใน Firestore
                                  await _Macro.add({
                                    "userEmail": widget.userEmail,
                                    "Foodname": name.text,
                                    "Protien": Protien.text,
                                    "Fat": Fat.text,
                                    "Carboheidrate": Carbo.text,
                                    "Calorie": cal.text
                                  });
                                  // ลบข้อมูลทั้งหมดใน UseIngredient
                                  QuerySnapshot useIngredientSnapshot =
                                      await _UseIngredient.get();
                                  for (QueryDocumentSnapshot doc
                                      in useIngredientSnapshot.docs) {
                                    await _UseIngredient.doc(doc.id).delete();
                                  }
                                  Fluttertoast.showToast(
                                      msg: "สร้างเมนูสำเร็จ"); // แสดงข้อความ
                                  setState(() {
                                    name.clear();
                                    Protien.clear();
                                    Fat.clear();
                                    Carbo.clear();
                                    cal.clear();
                                  });
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color.fromARGB(255, 13, 104, 61),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 15, horizontal: 20),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                              ),
                              child: const Text("สร้างเมนูนี้",
                                  style: TextStyle(
                                      fontSize: 20, color: Colors.white)),
                            ),
                            const SizedBox(width: 20),
                            // ปุ่มสำหรับเพิ่มวัตถุดิบ
                            IconButton(
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          Ingredientcard(menuName: name.text)),
                                );
                                if (result != null && result is String) {
                                  setState(() {
                                    name.text = result;
                                  });
                                }
                              },
                              icon: const Icon(Icons.add_circle,
                                  size: 30,
                                  color: Color.fromARGB(255, 13, 104, 61)),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.0),
                          child: Text(
                            "วัตถุดิบที่ใส่มา",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        // แสดงรายการวัตถุดิบที่เลือก
                        Column(
                          children: [
                            ListView.builder(
                              shrinkWrap: true, // ให้ขนาดพอดีกับจำนวนข้อมูล
                              physics:
                                  const NeverScrollableScrollPhysics(), // ป้องกันการเลื่อน
                              itemCount: filteredDocs.length,
                              itemBuilder: (context, index) {
                                var doc = filteredDocs[index];
                                return Card(
                                  elevation: 5,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 30,
                                      backgroundColor: const Color(0xFF8BC34A),
                                      child: FittedBox(
                                        child: Text(
                                          doc["Ingcalorie"].toString(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    title: Text("ชื่อเมนู : ${doc["Ingname"]}",
                                        style: const TextStyle(fontSize: 16)),
                                    subtitle: Text(
                                      "โปรตีน: ${doc["Ingprotein"]} คาร์บ: ${doc["Ingcarb"]} ไขมัน: ${doc["Ingfat"]}",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    trailing: IconButton(
                                      onPressed: () async {
                                        await FirebaseFirestore.instance
                                            .collection("UseIngredient")
                                            .doc(doc.id)
                                            .delete();
                                      },
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  // ฟังก์ชันสำหรับสร้าง TextField ป้อนข้อมูล
  Widget _buildInputField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 227, 231, 229),
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromARGB(255, 9, 77, 30)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromARGB(255, 14, 87, 49), width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      keyboardType: TextInputType.number,
      validator: (value) => value!.isEmpty ? 'กรุณากรอกข้อมูล' : null,
    );
  }

  // ฟังก์ชันสำหรับสร้าง TextField ชื่อเมนู
  Widget _buildInputText(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 227, 231, 229),
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromARGB(255, 9, 77, 30)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromARGB(255, 14, 87, 49), width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      validator: (value) => value!.isEmpty ? 'กรุณากรอกข้อมูล' : null,
    );
  }

  // ฟังก์ชันสำหรับสร้างคู่ Input (โปรตีน, ไขมัน)
  Widget _buildInputRow(String label1, TextEditingController controller1,
      String label2, TextEditingController? controller2) {
    return Row(
      children: [
        Expanded(child: _buildInputField(label1, controller1)),
        const SizedBox(width: 15),
        Expanded(
            child: controller2 != null
                ? _buildInputField(label2, controller2)
                : const SizedBox.shrink()),
      ],
    );
  }
}
