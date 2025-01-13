import 'package:cal_counting/screen/foodscreen.dart';
import 'package:cal_counting/screen/setting.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

class WelcomeScreen extends StatefulWidget {
  final String userEmail;
  const WelcomeScreen({super.key, required this.userEmail});

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  DateTime selectedDate = DateTime.now();

  get avatarTextColor => null;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color.fromARGB(255, 13, 104, 61),
            hintColor: const Color.fromARGB(255, 13, 104, 61),
            colorScheme: const ColorScheme.light(
                primary: Color.fromARGB(255, 13, 104, 61)),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

// ฟังก์ชัน _buildCircularProgress ใช้สร้าง UI แสดงแถบความคืบหน้าแบบวงกลม (Circular Progress Indicator)
// โดยแสดงค่าแคลอรีที่ใช้ไปเทียบกับ TDEE (Total Daily Energy Expenditure)

  Widget _buildCircularProgress(double totalCalories, double tdee) {
    // คำนวณเปอร์เซ็นต์ของแคลอรีที่ใช้ไป (percentage)
    // ถ้า tdee มีค่ามากกว่า 0 ให้คำนวณ percentage เป็น (totalCalories / tdee)
    // ถ้า tdee เท่ากับ 0 ให้กำหนด percentage เป็น 0 เพื่อป้องกันข้อผิดพลาดจากการหารด้วย 0
    double percentage = (tdee > 0) ? (totalCalories / tdee) : 0;

    return Stack(
      alignment: Alignment.center, // จัดตำแหน่งให้ทุกวิดเจ็ตอยู่กึ่งกลาง
      children: [
        // วงกลมแสดงความคืบหน้า
        SizedBox(
          width: 150, // กำหนดความกว้างของวงกลม
          height: 150, // กำหนดความสูงของวงกลม
          child: CircularProgressIndicator(
            value: percentage, // ค่าความคืบหน้าเป็นเปอร์เซ็นต์ (0.0 - 1.0)
            strokeWidth: 12, // กำหนดความหนาของเส้นวงกลม
            backgroundColor: Colors.grey.withOpacity(0.3), // สีพื้นหลังของวงกลม
            valueColor: const AlwaysStoppedAnimation<Color>(
                Color.fromARGB(255, 121, 231, 126)), // สีของความคืบหน้า (เขียว)
          ),
        ),
        // ข้อความแสดงแคลอรีที่ใช้ไปและ TDEE อยู่กึ่งกลางของวงกลม
        Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // จัดให้อยู่ตรงกลางในแนวตั้ง
          children: [
            // แสดงข้อความจำนวนแคลอรีที่ใช้ไปและค่า TDEE
            Text(
              "${totalCalories.toStringAsFixed(0)} / ${tdee.toStringAsFixed(0)}", // แปลงค่าเป็นเลขจำนวนเต็ม
              style: const TextStyle(
                fontSize: 18, // ขนาดตัวอักษร
                fontWeight: FontWeight.bold, // ตัวอักษรหนา
                color: Colors.white, // สีตัวอักษร
              ),
            ),
            const SizedBox(height: 5), // ระยะห่างระหว่างข้อความ 2 บรรทัด
            // แสดงข้อความ "แคลอรี" ใต้ข้อมูลแคลอรี
            const Text(
              "แคลอรี", // คำที่แสดง
              style: TextStyle(
                fontSize: 16, // ขนาดตัวอักษร
                color: Colors.white, // สีตัวอักษร
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final String userEmail = user?.email ?? '';

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(41.4), // ลดความสูงลง 10%
        child: AppBar(
          title: const Text("หน้าหลัก"),
          backgroundColor: const Color.fromARGB(255, 253, 254, 255),
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: IconButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            SettingScreen(userEmail: widget.userEmail)));
              },
              icon: const Icon(Icons.settings)),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 255, 255, 255)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Container(
  decoration: const BoxDecoration(
    image: DecorationImage(
      image: AssetImage(
        "assets/images/welcomeBG.gif", // ใส่ลิงก์รูปภาพของคุณที่นี่
      ),
      fit: BoxFit.cover, // ปรับให้รูปครอบคลุมพื้นที่ทั้งหมด
    ),
  ),
),
          StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("Userdata")
                .where("email", isEqualTo: userEmail)
                .snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView(
                padding: const EdgeInsets.all(10),
                children: snapshot.data!.docs.map((document) {
                  var tdee = document["tdee"];
                  var pro = document["protein_perday"];
                  var carb = document["Carbo_perday"];
                  var fat = document["Fat_perday"];

                  return StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection("Foodmacro")
                        .where(
                          "Date",
                          isEqualTo:
                              DateFormat('yyyy-MM-dd').format(selectedDate),
                        )
                        .where("userEmail", isEqualTo: userEmail)
                        .snapshots(),
                    builder:
                        (context, AsyncSnapshot<QuerySnapshot> foodSnapshot) {
                      if (!foodSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      double totalCalories = 0;
                      double totalProtein = 0;
                      double totalCarbs = 0;
                      double totalFat = 0;

                      for (var doc in foodSnapshot.data!.docs) {
                        totalCalories +=
                            double.tryParse(doc["Calorie"].toString()) ?? 0;
                        totalProtein +=
                            double.tryParse(doc["Protien"].toString()) ?? 0;
                        totalCarbs +=
                            double.tryParse(doc["Carboheidrate"].toString()) ??
                                0;
                        totalFat += double.tryParse(doc["Fat"].toString()) ?? 0;
                      }

                      return Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 7, 58, 34),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  _buildCircularProgress(totalCalories,
                                      tdee), // ใช้ตัวแสดงแคลอรีแบบวงกลม
                                  const SizedBox(height: 20),
                                  const Text("เป้าหมายสารอาหารต่อวัน",
                                      style: TextStyle(
                                          fontSize: 18, color: Colors.white)),
                                  const SizedBox(height: 10),
                                  _buildNutrientBar("โปรตีน", totalProtein, pro,
                                      const Color.fromARGB(255, 83, 141, 250)),
                                  _buildNutrientBar("คาร์โบไฮเดรต", totalCarbs,
                                      carb, const Color.fromARGB(255, 236, 120, 112)),
                                  _buildNutrientBar("ไขมัน", totalFat, fat,
                                      const Color.fromARGB(255, 248, 226, 98)),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 5, horizontal: 1),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 7, 58, 34),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        const Color.fromARGB(255, 255, 255, 255)
                                            .withOpacity(0.2),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.calendar_today,
                                      color: Color.fromARGB(
                                          255, 13, 104, 61)),
                                  const SizedBox(width: 5),
                                  Text(
                                      DateFormat('dd-MM-yyyy')
                                          .format(selectedDate),
                                      style: const TextStyle(fontSize: 18)),
                                ],
                              ),
                            ),
                          ),
                          ListView(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            children: foodSnapshot.data!.docs.map((doc) {
                              return Card(
                                color: const Color.fromARGB(255, 7, 58, 34),
                                elevation: 5,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 5),
                                child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 30,
                                      backgroundColor: const Color.fromARGB(255, 13, 104, 61),
                                      child: FittedBox(
                                        child: Text(
                                          doc["Calorie"].toString(),
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      "ชื่อเมนู : ${doc["Foodname"]}",
                                      style: const TextStyle(
                                          color: Color.fromARGB(255, 255, 255, 255)),
                                    ),
                                    subtitle: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "โปรตีน : (${doc["Protien"]}) คาร์บ : (${doc["Carboheidrate"]}) ไขมัน : (${doc["Fat"]})",
                                            style: const TextStyle(
                                                color: Color.fromARGB(
                                                    255, 255, 255, 255)),
                                          ),
                                        ),
                                        IconButton(
                                            onPressed: () async {
                                              await FirebaseFirestore.instance
                                                  .collection("Foodmacro")
                                                  .doc(doc.id)
                                                  .delete();
                                            },
                                            icon: const Icon(Icons.delete))
                                      ],
                                    )),
                              );
                            }).toList(),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) {
                                return Foodmenu(
                                  userEmail: userEmail,
                                );
                              }));
                            },
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color.fromARGB(255, 13, 104, 61),
                                shape: BoxShape.circle,
                                boxShadow: [
                                 // BoxShadow(
                                    //color: const Color.fromARGB(255, 49, 49, 49)
                                       // .withOpacity(0.5),
                                    //spreadRadius: 2,
                                    //blurRadius: 7,
                                  //),
                                ],
                              ),
                              padding: const EdgeInsets.all(15),
                              child: const Icon(Icons.add, color: Colors.white),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientBar(
      String label, double value, double goal, Color color) {
    double percentage = (goal > 0) ? (value / goal) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${value.toStringAsFixed(0)} g", // แสดงปริมาณที่ทานไปแล้ว
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            Text(
              "${goal.toStringAsFixed(0)} g", // แสดงเป้าหมาย
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
