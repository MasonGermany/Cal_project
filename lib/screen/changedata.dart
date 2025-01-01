// Import library สำหรับ Firestore, Firebase และ Flutter widget ที่จำเป็น
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// Widget Changedata ใช้สำหรับแก้ไขข้อมูลของผู้ใช้ โดยรับอีเมลผู้ใช้งานเป็นพารามิเตอร์
class Changedata extends StatefulWidget {
  final String userEmail; // อีเมลของผู้ใช้งานที่ต้องการแก้ไขข้อมูล
  const Changedata({super.key, required this.userEmail});

  @override
  State<Changedata> createState() => _ChangedataState();
}

// สร้าง State ของ Changedata
class _ChangedataState extends State<Changedata> {
  // กำหนด Key สำหรับ Form
  final formkey = GlobalKey<FormState>();

  // สร้างตัวแปร Controller สำหรับจัดการ TextField
  late TextEditingController TdeeController;
  late TextEditingController CarbperdayController;
  late TextEditingController ProperdayController;
  late TextEditingController FatperdayController;

  // กำหนด FirebaseApp สำหรับการเชื่อมต่อกับ Firebase
  final Future<FirebaseApp> firebase = Firebase.initializeApp();

  // อ้างอิงไปยัง Collection "Userdata" ใน Firestore
  final CollectionReference _userdata =
      FirebaseFirestore.instance.collection("Userdata");

  @override
  void initState() {
    super.initState();
    // กำหนดค่าเริ่มต้นให้กับ TextEditingController
    TdeeController = TextEditingController();
    CarbperdayController = TextEditingController();
    ProperdayController = TextEditingController();
    FatperdayController = TextEditingController();
  }

  @override
  void dispose() {
    // ลบ Controller ออกจากหน่วยความจำเมื่อ Widget ถูกลบ
    TdeeController.dispose();
    CarbperdayController.dispose();
    ProperdayController.dispose();
    FatperdayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("แก้ไขข้อมูล"), // หัวข้อ AppBar
        centerTitle: true, // จัดกึ่งกลางข้อความหัวข้อ
      ),
      body: StreamBuilder<QuerySnapshot>(
          // ดึงข้อมูลจาก Firestore โดยกรองด้วยอีเมลของผู้ใช้
          stream:
              _userdata.where("email", isEqualTo: widget.userEmail).snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> userdatasnapshot) {
            if (userdatasnapshot.connectionState == ConnectionState.waiting) {
              // แสดงตัวโหลดหากกำลังดึงข้อมูล
              return const Center(child: CircularProgressIndicator());
            }
            if (!userdatasnapshot.hasData || userdatasnapshot.data == null) {
              // แสดงข้อความเมื่อไม่มีข้อมูล
              return const Center(
                child: Text("ไม่พบข้อมูลของท่าน"),
              );
            }

            // ดึงข้อมูลจาก Firestore และกำหนดค่าลงใน TextField
            if (userdatasnapshot.data!.docs.isNotEmpty) {
              var doc = userdatasnapshot.data!.docs.first;
              if (TdeeController.text.isEmpty) {
                // เซ็ตค่าเริ่มต้นใน TextField จากข้อมูลใน Firestore
                TdeeController.text = doc["tdee"]?.toString() ?? "0";
                CarbperdayController.text =
                    doc["Carbo_perday"]?.toString() ?? "0";
                ProperdayController.text =
                    doc["protein_perday"]?.toString() ?? "0";
                FatperdayController.text = doc["Fat_perday"]?.toString() ?? "0";
              }
            }

            return SingleChildScrollView(
              // หน้าจอที่สามารถเลื่อนดูได้
              child: Column(
                children: [
                  Form(
                      // แบบฟอร์มสำหรับกรอกข้อมูล
                      key: formkey,
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          // สร้าง TextField แต่ละแถวสำหรับกรอกข้อมูล
                          buildTextFieldRow(
                              "ค่า TDEE", TdeeController, "โปรดใส่ข้อมูล"),
                          const SizedBox(height: 10),
                          buildTextFieldRow("คาร์บโบไฮเดรต",
                              CarbperdayController, "โปรดใส่ข้อมูล"),
                          const SizedBox(height: 10),
                          buildTextFieldRow(
                              "โปรตีน", ProperdayController, "โปรดใส่ข้อมูล"),
                          const SizedBox(height: 10),
                          buildTextFieldRow(
                              "ไขมัน", FatperdayController, "โปรดใส่ข้อมูล"),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 300,
                            child: FloatingActionButton(
                                // ปุ่มสำหรับอัพเดตข้อมูล
                                onPressed: () async {
                                  if (formkey.currentState != null &&
                                      formkey.currentState!.validate()) {
                                    // ตรวจสอบว่าแบบฟอร์มถูกต้อง
                                    formkey.currentState!.save();
                                    try {
                                      // ค้นหาเอกสารของผู้ใช้จาก Firestore
                                      QuerySnapshot snapshot = await _userdata
                                          .where("email",
                                              isEqualTo: widget.userEmail)
                                          .get();
                                      if (snapshot.docs.isNotEmpty) {
                                        String docId = snapshot.docs.first.id;
                                        // อัพเดตข้อมูลใน Firestore
                                        await _userdata.doc(docId).update({
                                          "tdee": double.tryParse(
                                              TdeeController.text),
                                          "Carbo_perday": double.tryParse(
                                              CarbperdayController.text),
                                          "protein_perday": double.tryParse(
                                              ProperdayController.text),
                                          "Fat_perday": double.tryParse(
                                              FatperdayController.text),
                                        });
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content:
                                                  Text("แก้ไขข้อมูลสำเร็จ")),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content:
                                                  Text("ไม่พบข้อมูลของท่าน")),
                                        );
                                      }
                                    } catch (e) {
                                      // แสดงข้อความเมื่อเกิดข้อผิดพลาด
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text("เกิดข้อผิดพลาด: $e")),
                                      );
                                    }
                                  }
                                },
                                child: const Text(
                                  "แก้ไขข้อมูล",
                                  style: TextStyle(fontSize: 18),
                                )),
                          )
                        ],
                      ))
                ],
              ),
            );
          }),
    );
  }

  // ฟังก์ชันสำหรับสร้าง TextField แถวเดียว
  Widget buildTextFieldRow(
      String label, TextEditingController controller, String errorMessage) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            // TextField ที่มีการตรวจสอบความถูกต้อง
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            ),
            validator: (value) => value!.isEmpty ? errorMessage : null,
          ),
        ),
      ],
    );
  }
}
