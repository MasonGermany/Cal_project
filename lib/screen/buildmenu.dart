import 'package:cal_counting/screen/ingredientcard.dart';
// นำเข้าไฟล์ ingredientcard.dart ซึ่งอาจเป็นหน้าจอหรือ widget สำหรับจัดการข้อมูลวัตถุดิบ

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
// นำเข้าชุดเครื่องมือ Firebase สำหรับการใช้งานฐานข้อมูล Firestore

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';
// นำเข้าชุดเครื่องมือ Flutter และ library สำหรับการแสดงข้อความแจ้งเตือน (toast) และการตรวจสอบข้อมูล (validator)

class Buildmenu extends StatefulWidget {
  // สร้าง StatefulWidget สำหรับหน้าจอสร้างเมนูอาหาร

  final String userEmail; // อีเมลของผู้ใช้
  final double? Ingprotien; // โปรตีนในวัตถุดิบ
  final String? Ingname; // ชื่อวัตถุดิบ
  final double? Ingcalorie; // แคลอรี่ในวัตถุดิบ
  final double? Ingcarb; // คาร์โบไฮเดรตในวัตถุดิบ
  final double? Ingfat; // ไขมันในวัตถุดิบ

  const Buildmenu(
      {Key? key,
      this.Ingprotien,
      this.Ingname,
      this.Ingcalorie,
      this.Ingcarb,
      this.Ingfat,
      required this.userEmail})
      : super(key: key);

  @override
  State<Buildmenu> createState() => _BuildmenuState();
  // ระบุ State ที่ใช้กับ Widget นี้
}

class _BuildmenuState extends State<Buildmenu> {
  final formkey = GlobalKey<FormState>();
  // กำหนด GlobalKey สำหรับจัดการ Form

  late TextEditingController Protien;
  late TextEditingController Carbo;
  late TextEditingController Fat;
  late TextEditingController name;
  late TextEditingController cal;
  // กำหนดตัวแปร TextEditingController สำหรับการกรอกข้อมูล

  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  // เริ่มต้น Firebase

  CollectionReference _Macro =
      FirebaseFirestore.instance.collection("Foodmacro");
  // อ้างอิง Collection "Foodmacro" ใน Firestore สำหรับบันทึกข้อมูลเมนูอาหาร

  CollectionReference _UseIngredient =
      FirebaseFirestore.instance.collection("UseIngredient");
  // อ้างอิง Collection "UseIngredient" ใน Firestore สำหรับเก็บวัตถุดิบที่ใช้

  void initState() {
    super.initState();
    Protien = TextEditingController();
    Carbo = TextEditingController();
    Fat = TextEditingController();
    name = TextEditingController(text: widget.Ingname ?? "");
    cal = TextEditingController();
    // กำหนดค่าเริ่มต้นให้กับ TextEditingController
  }

  void dispose() {
    // ล้างข้อมูลเมื่อ Widget ถูกทำลาย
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
        title: Text("สร้างเมนูอาหารของคุณ"),
        // กำหนดชื่อ AppBar
        backgroundColor: Color.fromARGB(255, 95, 228, 7),
        centerTitle: true,
        automaticallyImplyLeading: false,
        // ลบปุ่มย้อนกลับ
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _UseIngredient.snapshots(),
        // ใช้ StreamBuilder สำหรับติดตามการเปลี่ยนแปลงข้อมูลวัตถุดิบจาก Firestore

        builder: (context, AsyncSnapshot<QuerySnapshot> ingresnapshot) {
          if (!ingresnapshot.hasData) {
            return Center(child: CircularProgressIndicator());
            // แสดง Progress Indicator หากข้อมูลยังโหลดไม่เสร็จ
          }

          // คำนวณค่าโภชนาการรวมจากวัตถุดิบทั้งหมด
          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;

          ingresnapshot.data!.docs.forEach((doc) {
            totalCalories += doc["Ingcalorie"] ?? 0;
            totalProtein += doc["Ingprotein"] ?? 0;
            totalCarbs += doc["Ingcarb"] ?? 0;
            totalFat += doc["Ingfat"] ?? 0;
          });

          // อัปเดตค่า TextEditingController ด้วยข้อมูลที่คำนวณได้
          cal.text = totalCalories.toString();
          Protien.text = totalProtein.toString();
          Carbo.text = totalCarbs.toString();
          Fat.text = totalFat.toString();

          return Column(
            children: [
              Form(
                key: formkey,
                child: Column(
                  children: [
                    Text("เมนูของคุณ", style: TextStyle(fontSize: 25)),
                    SizedBox(height: 10),
                    // ช่องกรอกชื่อเมนู
                    SizedBox(
                        height: 40,
                        width: 300,
                        child: _FormfiedText(controller: name)),
                    SizedBox(height: 10),
                    // ส่วนสำหรับกรอกโภชนาการ
                    Text("โภชนาการ(กรัม)", style: TextStyle(fontSize: 25)),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Textlabel("โปรตีน"),
                        SizedBox(width: 10),
                        SizedBox(
                            height: 40,
                            width: 100,
                            child: _FormfiedNum(controller: Protien)),
                        SizedBox(width: 10),
                        SizedBox(
                            height: 40,
                            width: 100,
                            child: _FormfiedNum(controller: Fat)),
                        SizedBox(width: 10),
                        _Textlabel("ไขมัน"),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Textlabel("คาร์โบไฮเดรต"),
                        SizedBox(width: 10),
                        SizedBox(
                            height: 40,
                            width: 200,
                            child: _FormfiedNum(controller: Carbo))
                      ],
                    ),
                    Column(
                      children: [
                        _Textlabel("ปริมาณแคลอรี่"),
                        SizedBox(height: 10),
                        SizedBox(
                            height: 40,
                            width: 350,
                            child: _FormfiedNum(controller: cal)),
                        SizedBox(
                          width: 400,
                          height: 40,
                          child: ElevatedButton(
                            // ฟังก์ชันกดปุ่มเพื่อบันทึกข้อมูล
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
                            child: Text("สร้างเมนูนี้",
                                style: TextStyle(fontSize: 20)),
                          ),
                        ),
                        IconButton(
                          // ปุ่มเพิ่มวัตถุดิบ
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    Ingredientcard(menuName: name.text),
                              ),
                            );
                            if (result != null && result is String) {
                              setState(() {
                                name.text = result;
                              });
                            }
                          },
                          icon: Icon(Icons.add),
                        )
                      ],
                    ),
                  ],
                ),
              ),
              // แสดงข้อมูลวัตถุดิบจาก Firestore
              ListView(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: ingresnapshot.data!.docs.map((doc) {
                  return Card(
                    child: ListTile(
                        title: Text("ชื่อวัตถุดิบ : ${doc["Ingname"]}"),
                        subtitle: Row(
                          children: [
                            Expanded(
                              child: Text(
                                  "โปรตีน: ${doc["Ingprotein"]} ไขมัน: ${doc["Ingfat"]}"),
                            ),
                            IconButton(
                                onPressed: () async {
                                  await FirebaseFirestore.instance
                                      .collection("UseIngredient")
                                      .doc(doc.id)
                                      .delete();
                                },
                                icon: Icon(Icons.delete))
                          ],
                        )),
                  );
                }).toList(),
              )
            ],
          );
        },
      ),
    );
  }
}

// Widget สำหรับป้ายข้อความข้าง TextFormField
Widget _Textlabel(String label) {
  return Text(label, style: TextStyle(fontSize: 18));
}

// Widget สำหรับ TextFormField ที่รับเฉพาะตัวเลข
Widget _FormfiedNum({required TextEditingController controller}) {
  return TextFormField(
    keyboardType: TextInputType.numberWithOptions(),
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}

// Widget สำหรับ TextFormField ที่รับข้อความและตัวเลข
Widget _FormfiedText({required TextEditingController controller}) {
  return TextFormField(
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}
