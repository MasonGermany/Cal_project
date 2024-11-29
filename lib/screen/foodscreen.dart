import 'package:cal_counting/model/foodcal.dart';
import 'package:cal_counting/provider/foodcal_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Foodmenu extends StatefulWidget {
  final String userEmail;
  const Foodmenu({super.key, required this.userEmail});

  @override
  State<Foodmenu> createState() => _FoodmenuState();
}

class _FoodmenuState extends State<Foodmenu> {
  final formkey = GlobalKey<FormState>();
  final MenuController = TextEditingController();
  final ProtienController = TextEditingController();
  final CarbController = TextEditingController();
  final FatController = TextEditingController();
  final CalController = TextEditingController();

  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  CollectionReference _Foodmacro =
      FirebaseFirestore.instance.collection("Foodmacro");

  Foodcal foodcal = Foodcal(
      foodname: '',
      cal: 0,
      protake: 0,
      carbtake: 0,
      fattake: 0,
      eattime: DateTime.now());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("เมนูที่คุณทาน",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.amber,
        elevation: 5,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("Foodmacro")
                .where("userEmail", isEqualTo: widget.userEmail)
                .snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot> foodSnapshot) {
              if (!foodSnapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }
              Set<String> uniqueFoodname = {};
              List<QueryDocumentSnapshot> filteredDocs = [];
              for (var doc in foodSnapshot.data!.docs) {
                String foodname = doc["Foodname"];
                if (!uniqueFoodname.contains(foodname)) {
                  uniqueFoodname.add(foodname);
                  filteredDocs.add(doc);
                }
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: formkey,
                      child: Column(
                        children: [
                          SizedBox(height: 20),
                          buildTextFieldRow(
                              "ชื่อเมนู", MenuController, "กรุณาใส่ชื่อเมนู"),
                          SizedBox(height: 20),
                          buildInputRow("โปรตีน", ProtienController),
                          SizedBox(height: 20),
                          buildInputRow("คาร์โบไฮเดรต", CarbController),
                          SizedBox(height: 20),
                          buildInputRow("ไขมัน", FatController),
                          SizedBox(height: 20),
                          buildInputRow(
                            "แคลอรี่",
                            CalController,
                          ),
                          SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () async {
                              if (formkey.currentState!.validate()) {
                                formkey.currentState!.save();
                                DateTime date = DateTime.now();

                                String formattedDate =
                                    "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                                var Menuname = MenuController.text;
                                var Pronum = ProtienController.text;
                                var Carnnum = CarbController.text;
                                var fatnum = FatController.text;
                                var Calnum = CalController.text;

                                Foodcal statement = Foodcal(
                                    foodname:
                                        Menuname, // ใช้ค่าที่ผู้ใช้กรอกใน MenuController
                                    cal: double.parse(Calnum),
                                    protake: double.parse(Pronum),
                                    carbtake: double.parse(Carnnum),
                                    fattake: double.parse(fatnum),
                                    eattime: DateTime.now());

                                // บันทึกข้อมูลลง Firestore
                                await _Foodmacro.add({
                                  "userEmail": widget.userEmail,
                                  "Foodname":
                                      statement.foodname, // บันทึกชื่อเมนู
                                  "Protien": statement.protake,
                                  "Carboheidrate": statement.carbtake,
                                  "Fat": statement.fattake,
                                  "Calorie": statement.cal,
                                  "Date": formattedDate,
                                });

                                var provider = Provider.of<FoodcalProvider>(
                                    context,
                                    listen: false);
                                provider.adFoodcal(statement);

                                Navigator.pop(context);
                              }
                            },
                            child:
                                Text("บันทึก", style: TextStyle(fontSize: 18)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              textStyle: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // รายการเมนูที่เคยทาน
                          const Text(
                            "เมนูที่เคยทาน",
                            style: TextStyle(fontSize: 20),
                          ),
                          SizedBox(
                            height: 300,
                            child: ListView.builder(
                              itemCount: filteredDocs.length,
                              itemBuilder: (context, index) {
                                var doc = filteredDocs[index];
                                return Card(
                                  elevation: 5,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 5),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 5),
                                    leading: CircleAvatar(
                                      radius: 30,
                                      child: FittedBox(
                                        child: Text(doc["Calorie"].toString()),
                                      ),
                                    ),
                                    title:
                                        Text("ชื่อเมนู : ${doc["Foodname"]}"),
                                    subtitle: Text(
                                      "โปรตีน: ${doc["Protien"]} คาร์บ: ${doc["Carboheidrate"]} ไขมัน: ${doc["Fat"]}",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    //คำสังปุ่มลบ
                                    trailing: IconButton(
                                        onPressed: () async {
                                          await FirebaseFirestore.instance
                                              .collection("Foodmacro")
                                              .doc(doc.id)
                                              .delete();
                                        },
                                        icon: Icon(Icons.delete)),
                                    onTap: () async {
                                      DateTime date = DateTime.now();
                                      String formattedDate =
                                          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                                      await _Foodmacro.add({
                                        "Foodname": doc["Foodname"],
                                        "Protien": doc["Protien"],
                                        "Carboheidrate": doc["Carboheidrate"],
                                        "Fat": doc["Fat"],
                                        "Calorie": doc["Calorie"],
                                        "Date": formattedDate,
                                        "userEmail": widget.userEmail
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
      ),
    );
  }

  // Helper method to create the text fields with labels
  Widget buildTextFieldRow(
      String label, TextEditingController controller, String errorMessage) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            ),
            validator: (value) => value!.isEmpty ? errorMessage : null,
            onSaved: (value) {
              setState(() {
                foodcal.foodname = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  // Helper method to create the input rows
  Widget buildInputRow(String label, TextEditingController controller) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 15, horizontal: 10),
            ),
            keyboardType: TextInputType.number,
            onSaved: (value) {
              setState(() {
                if (label == "โปรตีน") {
                  foodcal.protake = double.parse(value!);
                } else if (label == "คาร์โบไฮเดรต") {
                  foodcal.carbtake = double.parse(value!);
                } else if (label == "ไขมัน") {
                  foodcal.fattake = double.parse(value!);
                } else if (label == "แคลอรี่") {
                  foodcal.cal = double.parse(value!);
                }
              });
            },
          ),
        ),
      ],
    );
  }
}
