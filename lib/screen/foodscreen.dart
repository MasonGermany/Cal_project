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
  final CollectionReference _Foodmacro =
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
        title: const Text("เมนูที่คุณทาน",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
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
              return const Center(child: CircularProgressIndicator());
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
                    child: Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            buildTextFieldRow(
                                "ชื่อเมนู", MenuController, "กรุณาใส่ชื่อเมนู"),
                            const SizedBox(height: 20),
                            buildInputRow("โปรตีน", ProtienController),
                            const SizedBox(height: 20),
                            buildInputRow("คาร์โบไฮเดรต", CarbController),
                            const SizedBox(height: 20),
                            buildInputRow("ไขมัน", FatController),
                            const SizedBox(height: 20),
                            buildInputRow("แคลอรี่", CalController),
                            const SizedBox(height: 30),
                            ElevatedButton(
                              onPressed: () async {
                                if (formkey.currentState!.validate()) {
                                  formkey.currentState!.save();
                                  DateTime date = DateTime.now();
                                  String formattedDate =
                                      "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

                                  Foodcal statement = Foodcal(
                                      foodname: MenuController.text,
                                      cal: double.parse(CalController.text),
                                      protake: double.parse(ProtienController.text),
                                      carbtake: double.parse(CarbController.text),
                                      fattake: double.parse(FatController.text),
                                      eattime: DateTime.now());

                                  await _Foodmacro.add({
                                    "userEmail": widget.userEmail,
                                    "Foodname": statement.foodname,
                                    "Protien": statement.protake,
                                    "Carboheidrate": statement.carbtake,
                                    "Fat": statement.fattake,
                                    "Calorie": statement.cal,
                                    "Date": formattedDate,
                                  });

                                  Provider.of<FoodcalProvider>(context,
                                          listen: false)
                                      .adFoodcal(statement);

                                  Navigator.pop(context);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(255, 7, 58, 34),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                textStyle: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              child: const Text("บันทึก",
                                  style: TextStyle(fontSize: 18)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    "เมนูที่เคยทาน",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      var doc = filteredDocs[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 30,
                            backgroundColor: const Color(0xFFFF0739),
                            child: FittedBox(
                              child: Text(
                                doc["Calorie"].toString(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          title: Text(
                            "ชื่อเมนู : ${doc["Foodname"]}",
                            style: const TextStyle(fontSize: 16),
                          ),
                          subtitle: Text(
                            "โปรตีน: ${doc["Protien"]} คาร์บ: ${doc["Carboheidrate"]} ไขมัน: ${doc["Fat"]}",
                            style: const TextStyle(fontSize: 13),
                          ),
                          trailing: IconButton(
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection("Foodmacro")
                                  .doc(doc.id)
                                  .delete();
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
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
                              "userEmail": widget.userEmail,
                            });

                            Navigator.pop(context);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget buildTextFieldRow(
      String label, TextEditingController controller, String errorMessage) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
      validator: (value) => value!.isEmpty ? errorMessage : null,
    );
  }

  Widget buildInputRow(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
      keyboardType: TextInputType.number,
    );
  }
}
