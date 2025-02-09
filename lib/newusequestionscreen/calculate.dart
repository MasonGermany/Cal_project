import 'package:cal_counting/screen/mainscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class CalculateScreen extends StatefulWidget {
  final String email;
  final String gender;
  final double weight;
  final double height;
  final String selectedday;
  final int age;
  final double bodyfat;

  const CalculateScreen({
    super.key,
    required this.email,
    required this.gender,
    required this.weight,
    required this.height,
    required this.selectedday,
    required this.age,
    required this.bodyfat,
  });

  @override
  State<CalculateScreen> createState() => _CalculateScreenState();
}

class _CalculateScreenState extends State<CalculateScreen> {
  final formkey = GlobalKey<FormState>();
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  final CollectionReference _userdatacollection =
      FirebaseFirestore.instance.collection("Userdata");

  double Lbm(double weight, double bodyfat) {
    return (weight * (1 - bodyfat));
  }

  double bmr(double Lbm) {
    return (370 + (21.6 * Lbm));
  }

  @override
  Widget build(BuildContext context) {
    double Leanbody = Lbm(widget.weight, widget.bodyfat);
    double basal = bmr(Leanbody);
    double tdee = 0;
    String activitylevel = widget.selectedday.toLowerCase().trim();

    num sedentary = 1.2;
    num lightly = 1.375;
    num moderately = 1.55;
    num active = 1.725;
    num superac = 1.9;

    if (activitylevel == "ไม่ออกกำลังกายเลย") {
      tdee = basal * sedentary;
    } else if (activitylevel == "ออกกำลังกายเบา ๆ (1-3 ครั้ง/สัปดาห์)") {
      tdee = basal * lightly;
    } else if (activitylevel == "ออกกำลังกายปานกลาง (3-5 ครั้ง/สัปดาห์)") {
      tdee = basal * moderately;
    } else if (activitylevel == "ออกกำลังกายหนัก (6-7 ครั้ง/สัปดาห์)") {
      tdee = basal * active;
    } else if (activitylevel == "ออกกำลังกายหนักมาก (ฝึกซ้อมแบบนักกีฬา)") {
      tdee = basal * superac;
    }

    double properday = widget.weight * 1.8;

    double fatperday = (tdee * 0.25) / 9;
    double calpro = properday * 4;
    double calfat = fatperday * 9;
    double carbperday = (tdee - (calpro + calfat)) / 4;
    double realbodyfate = widget.bodyfat * 100;
    return Scaffold(
      appBar: AppBar(
        title: const Text("ข้อมูลการคำนวณ"),
        backgroundColor:
            const Color(0xFF66BB6A), // Light Green color for app bar
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/dayBG.gif"),
            fit: BoxFit.cover,
          ),
        ),
        child: Form(
          key: formkey,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  const Text(
                    "ข้อมูลการคำนวณ",
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  _InfoCard(
                    label: "TDEE",
                    value: tdee.toStringAsFixed(2),
                    textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  _InfoCard(
                    label: "โปรตีน",
                    value: properday.toStringAsFixed(2),
                    unit: "กรัม",
                    textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  _InfoCard(
                    label: "คาร์โบไฮเดรต",
                    value: carbperday.toStringAsFixed(2),
                    unit: "กรัม",
                    textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  _InfoCard(
                    label: "ไขมัน",
                    value: fatperday.toStringAsFixed(2),
                    unit: "กรัม",
                    textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  _InfoCard(
                    label: "เปอร์เซ็นไขมัน",
                    value: realbodyfate.toStringAsFixed(2),
                    unit: "%",
                    textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF66BB6A), // Light green button
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        shadowColor:
                            Colors.green.withOpacity(0.6), // Green shadow
                        elevation: 15,
                      ),
                      onPressed: () async {
                        final collection = FirebaseFirestore.instance.collection(
                            "Userdata"); // แทนที่ด้วยชื่อ collection จริงของคุณ

                        // ค้นหาเอกสารที่มี email ตรงกัน
                        var querySnapshot = await collection
                            .where("email", isEqualTo: widget.email)
                            .get();

                        // ใช้ batch เพื่อลบเอกสารทั้งหมดในครั้งเดียว
                        WriteBatch batch = FirebaseFirestore.instance.batch();
                        for (var doc in querySnapshot.docs) {
                          batch.delete(doc.reference);
                        }
                        await batch.commit(); // ทำการลบเอกสารทั้งหมด

                        if (formkey.currentState != null &&
                            formkey.currentState!.validate()) {
                          formkey.currentState!.save();
                          _userdatacollection.add({
                            "email": widget.email,
                            "gender": widget.gender,
                            "weight": widget.weight,
                            "height": widget.height,
                            "selectedday": widget.selectedday,
                            "age": widget.age,
                            "bodyfat": widget.bodyfat,
                            "tdee": tdee,
                            "protein_perday": properday,
                            "Carbo_perday": carbperday,
                            "Fat_perday": fatperday,
                          }).then((value) {
                            print("User data saved");
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Data saved successfully")),
                            );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => Mainscreen(
                                        userEmail: widget.email,
                                      )),
                            );
                          }).catchError((error) {
                            print("Failed to save data $error");
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Failed to save data")),
                            );
                          });
                        }
                      },
                      child: const Text(
                        "บันทึกข้อมูล",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final TextStyle? textStyle;

  const _InfoCard({
    required this.label,
    required this.value,
    this.unit,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1), // Light green card background
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.green
                .withOpacity(0.3), // Green shadow with lower opacity
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textStyle ??
                const TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Row(
            children: [
              Text(
                value,
                style: textStyle ??
                    const TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                    ),
              ),
              if (unit != null)
                Text(
                  ' $unit',
                  style: textStyle ??
                      const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
