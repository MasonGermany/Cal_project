import 'package:cal_counting/model/Ingcal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class BuildIngredient extends StatefulWidget {
  const BuildIngredient({super.key});

  @override
  State<BuildIngredient> createState() => _BuildIngredientState();
}

class _BuildIngredientState extends State<BuildIngredient> {
  final formkey = GlobalKey<FormState>();
  final IngredientController = TextEditingController();
  final ProingController = TextEditingController();
  final CarbingtController = TextEditingController();
  final FatingController = TextEditingController();
  final CalingController = TextEditingController();
  final Future<FirebaseApp> firebase = Firebase.initializeApp();
  final CollectionReference _Ingredient =
      FirebaseFirestore.instance.collection("Ingredient");

  Ingcal ingcal = Ingcal(
    Ingname: '',
    Ingcalor: 0,
    Ingprotien: 0,
    Ingcarb: 0,
    Ingfat: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "สร้างวัตถุดิบ",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 13, 104, 61),
        elevation: 4.0,
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/ingBG.gif"),
                fit: BoxFit.cover, // ทำให้รูปเต็มหน้าจอ
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Form(
                key: formkey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildSectionTitle("รายละเอียดวัตถุดิบ"),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: "ชื่อวัตถุดิบ",
                      controller: IngredientController,
                      keyboardType: TextInputType.text,
                      errorMessage: "กรุณากรอกชื่อวัตถุดิบ",
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: "โปรตีน (กรัม)",
                      controller: ProingController,
                      keyboardType: TextInputType.number,
                      errorMessage: "กรุณากรอกปริมาณโปรตีน",
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: "คาร์โบไฮเดรต (กรัม)",
                      controller: CarbingtController,
                      keyboardType: TextInputType.number,
                      errorMessage: "กรุณากรอกปริมาณคาร์โบไฮเดรต",
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: "ไขมัน (กรัม)",
                      controller: FatingController,
                      keyboardType: TextInputType.number,
                      errorMessage: "กรุณากรอกปริมาณไขมัน",
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      label: "แคลอรี่ (kcal)",
                      controller: CalingController,
                      keyboardType: TextInputType.number,
                      errorMessage: "กรุณากรอกปริมาณแคลอรี่",
                    ),
                    const SizedBox(height: 30),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color.fromARGB(255, 13, 104, 61),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required String errorMessage,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromARGB(255, 13, 104, 61)),
        filled: true,
        fillColor: const Color.fromARGB(255, 240, 255, 240),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromARGB(255, 13, 104, 61), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) => value!.isEmpty ? errorMessage : null,
    );
  }

  Widget _buildSaveButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () async {
          if (formkey.currentState!.validate()) {
            formkey.currentState!.save();
            var Ingrename = IngredientController.text;
            var ProIng = ProingController.text;
            var CarbIng = CarbingtController.text;
            var FatIng = FatingController.text;
            var Caling = CalingController.text;
            Ingcal statement = Ingcal(
              Ingname: Ingrename,
              Ingcalor: double.parse(Caling),
              Ingprotien: double.parse(ProIng),
              Ingcarb: double.parse(CarbIng),
              Ingfat: double.parse(FatIng),
            );
            await _Ingredient.add({
              "Ingname": statement.Ingname,
              "Ingprotein": statement.Ingprotien,
              "Ingcarb": statement.Ingcarb,
              "Ingfat": statement.Ingfat,
              "Ingcalorie": statement.Ingcalor,
              "Ingamount(g)": "100",
            });
            Navigator.pop(context);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 13, 104, 61),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          "บันทึก",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}
