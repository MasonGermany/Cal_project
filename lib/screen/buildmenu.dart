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
}

class _BuildmenuState extends State<Buildmenu> {
  final formkey = GlobalKey<FormState>();
  late TextEditingController Protien;
  late TextEditingController Carbo;
  late TextEditingController Fat;
  late TextEditingController name;
  late TextEditingController cal;

  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _Menu = FirebaseFirestore.instance.collection("FoodMenu");
  CollectionReference _Macro =
      FirebaseFirestore.instance.collection("Foodmacro");
  CollectionReference _UseIngredient =
      FirebaseFirestore.instance.collection("UseIngredient");

  void initState() {
    super.initState();
    Protien = TextEditingController();
    Carbo = TextEditingController();
    Fat = TextEditingController();
    name = TextEditingController(text: widget.Ingname ?? "");
    cal = TextEditingController();
  }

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
        title: Text("สร้างเมนูอาหารของคุณ"),
        backgroundColor: Color.fromARGB(255, 95, 228, 7),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _UseIngredient.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> ingresnapshot) {
          if (!ingresnapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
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
                    Text("เมนูของท่าน", style: TextStyle(fontSize: 25)),
                    SizedBox(height: 10),
                    SizedBox(
                        height: 40,
                        width: 300,
                        child: _FormfiedText(controller: name)),
                    SizedBox(height: 10),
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
                    SizedBox(height: 10),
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
                    SizedBox(height: 10),
                    Column(
                      children: [
                        _Textlabel("ปริมาณแคลอรี่"),
                        SizedBox(height: 10),
                        SizedBox(
                            height: 40,
                            width: 350,
                            child: _FormfiedNum(controller: cal)),
                        SizedBox(height: 10),
                        SizedBox(
                          width: 400,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (formkey.currentState!.validate()) {
                                formkey.currentState!.save();
                                await _Macro.add({
                                  "userEmail": widget.userEmail,
                                  "Foodname": name.text,
                                  "Protien": Protien.text,
                                  "Fat": Fat.text,
                                  "Carboheidrate": Carbo.text,
                                  "Calorie": cal.text
                                });
                                name.clear();
                                Protien.clear();
                                Fat.clear();
                                Carbo.clear();
                                cal.clear();
                                QuerySnapshot snapshot =
                                    await _UseIngredient.get();
                                for (QueryDocumentSnapshot doc
                                    in snapshot.docs) {
                                  await doc.reference.delete();
                                }
                                Fluttertoast.showToast(msg: "สร้างเมนูสำเร็จ");
                              }
                            },
                            child: Text("สร้างเมนูนี้",
                                style: TextStyle(fontSize: 20)),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.white),
                          ),
                        ),
                        IconButton(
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
              ListView(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: ingresnapshot.data!.docs.map((doc) {
                  return Card(
                    color: Colors.white,
                    elevation: 5,
                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                    child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              const Color.fromARGB(255, 248, 211, 0),
                          child: FittedBox(
                            child: Text(
                              doc["Ingcalorie"].toString(),
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        title: Text(
                          "ชื่อวัตถุดิบ : ${doc["Ingname"]} ปริมาณ : ${doc["Ingamount(g)"]} กรัม",
                          style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                        ),
                        subtitle: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "โปรตีน : (${doc["Ingprotein"]}) คาร์บ : (${doc["Ingcarb"]}) ไขมัน : (${doc["Ingfat"]})",
                                style: TextStyle(
                                    color: const Color.fromARGB(255, 0, 0, 0)),
                              ),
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
              // ส่วนที่แสดงผลข้อมูลจาก Firestore จะอยู่ที่นี่ ถ้าต้องการแสดงผล
              // สามารถเพิ่ม Widget สำหรับแสดงข้อมูลในที่นี้
            ],
          );
        },
      ),
    );
  }
}

// Widget text ข้างๆช่อง Textformfield
Widget _Textlabel(String label) {
  return Text(
    label,
    style: TextStyle(fontSize: 18),
  );
}

//widget Textformfield ที่กรอกได้เฉพาะตัวเลข
Widget _FormfiedNum({required TextEditingController controller}) {
  return TextFormField(
    validator: RequiredValidator(errorText: ""),
    keyboardType: TextInputType.numberWithOptions(),
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}

//widget Textformfield ที่กรอกได้ทั้งตัวอักษรและตัวเลข
Widget _FormfiedText({required TextEditingController controller}) {
  return TextFormField(
    validator: RequiredValidator(errorText: ""),
    controller: controller,
    decoration: InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
  );
}
