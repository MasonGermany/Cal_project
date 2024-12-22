import 'package:cal_counting/model/profile.dart'; // นำเข้าคลาส Profile สำหรับเก็บข้อมูลผู้ใช้งาน
import 'package:cal_counting/newusequestionscreen/gender.dart'; // นำเข้าหน้าจอ Gender สำหรับการกำหนดเพศผู้ใช้
import 'package:firebase_auth/firebase_auth.dart'; // ใช้สำหรับการยืนยันตัวตนด้วย Firebase Authentication
import 'package:firebase_core/firebase_core.dart'; // ใช้สำหรับการเริ่มต้นใช้งาน Firebase
import 'package:flutter/material.dart'; // ใช้สำหรับการสร้าง UI
import 'package:fluttertoast/fluttertoast.dart'; // ใช้สำหรับแสดงข้อความแจ้งเตือน (Toast)
import 'package:form_field_validator/form_field_validator.dart'; // ใช้สำหรับการตรวจสอบความถูกต้องของฟอร์ม
import 'package:google_sign_in/google_sign_in.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState(); // กำหนด State ของหน้าจอ Register
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  Future<void> _registerWithGoogle() async {
    try {
      await FirebaseAuth.instance.signOut();
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final UserCredential userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        Fluttertoast.showToast(
          msg: "ลงทะเบียนสำเร็จ: ${userCredential.user?.displayName}",
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                Gender(email: userCredential.user?.email ?? ""),
          ),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "เกิดข้อผิดพลาด: $e",
        gravity: ToastGravity.CENTER,
      );
    }
  }

  final _textcontroller = TextEditingController(); // ควบคุม TextField ของอีเมล
  final formkey = GlobalKey<FormState>(); // Key สำหรับฟอร์ม
  Profile profile = Profile(
    email: '', // อีเมลของผู้ใช้
    password: '', // รหัสผ่านของผู้ใช้
    gender: '', // เพศของผู้ใช้
    weight: 0, // น้ำหนักของผู้ใช้
    height: 0, // ส่วนสูงของผู้ใช้
  );
  final Future<FirebaseApp> firebase =
      Firebase.initializeApp(); // เริ่มต้น Firebase
  bool _isObscure = true; // กำหนดสถานะการซ่อน/แสดงรหัสผ่าน

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase, // ตรวจสอบสถานะการเริ่มต้น Firebase
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // กรณีมีข้อผิดพลาดในการเริ่มต้น Firebase
          return Scaffold(
            appBar: AppBar(
              title: Text("Error"), // แสดงข้อผิดพลาด
            ),
            body: Center(child: Text("${snapshot.error}")),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          // กรณี Firebase เริ่มต้นเสร็จสมบูรณ์
          return Scaffold(
            appBar: AppBar(
              title: Text("ย้อนกลับ",
                  style: TextStyle(color: const Color.fromARGB(255, 7, 7, 7))),
              backgroundColor: const Color.fromARGB(255, 44, 245, 121)
                  .withOpacity(0.2), // สีพื้นหลังแบบโปร่งใส
            ),
            body: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                      "https://i.pinimg.com/564x/0a/42/3f/0a423f86e64be2ab17e2d836fa427e8f.jpg"), // พื้นหลัง
                  fit: BoxFit.cover, // ปรับขนาดภาพให้เต็มหน้าจอ
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20), // ระยะขอบของ Container
                  child: SingleChildScrollView(
                    child: Form(
                      key: formkey, // ใช้ key ในการจัดการฟอร์ม
                      child: Container(
                        width: double.infinity, // ความกว้างเต็มหน้าจอ
                        constraints: BoxConstraints(
                            maxWidth: 400), // จำกัดความกว้างของฟอร์ม
                        color: Colors.transparent, // พื้นหลังโปร่งใส
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 20), // ระยะห่างด้านบน
                            Center(
                              child: Text("สมัครสมาชิก",
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black)), // ชื่อฟอร์ม
                            ),
                            SizedBox(height: 10),
                            Text("Email",
                                style: TextStyle(
                                    fontSize: 18,
                                    color:
                                        Colors.black)), // ป้ายกำกับสำหรับอีเมล
                            TextFormField(
                              controller:
                                  _textcontroller, // ผูก TextField กับตัวควบคุม
                              decoration: InputDecoration(
                                hintText: "โปรดป้อนอีเมล", // ข้อความตัวอย่าง
                                hintStyle: TextStyle(color: Colors.grey),
                                filled: true, // พื้นหลังสีขาว
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  // ปุ่มลบข้อความ
                                  onPressed: () {
                                    _textcontroller.clear();
                                  },
                                  icon: Icon(Icons.clear),
                                ),
                              ),
                              validator: MultiValidator([
                                // การตรวจสอบความถูกต้อง
                                RequiredValidator(errorText: "กรุณาป้อนอีเมล"),
                                EmailValidator(
                                    errorText: "กรุณาใส่อีเมลให้ถูกต้อง"),
                              ]).call,
                              keyboardType: TextInputType
                                  .emailAddress, // คีย์บอร์ดสำหรับอีเมล
                              onSaved: (String? email) {
                                profile.email = email!; // บันทึกค่าอีเมล
                              },
                            ),
                            const SizedBox(height: 10),
                            Text("Password",
                                style: TextStyle(
                                    fontSize: 18, color: Colors.black)),
                            TextFormField(
                              decoration: InputDecoration(
                                hintText: "โปรดใส่รหัสผ่าน",
                                hintStyle: TextStyle(color: Colors.grey),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  // ปุ่มแสดง/ซ่อนรหัสผ่าน
                                  onPressed: () {
                                    setState(() {
                                      _isObscure = !_isObscure;
                                    });
                                  },
                                  icon: Icon(
                                    _isObscure
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                              validator: RequiredValidator(
                                      errorText: "กรุณาป้อนรหัสผ่าน")
                                  .call,
                              obscureText: _isObscure, // ซ่อนรหัสผ่าน
                              onSaved: (String? password) {
                                profile.password = password!; // บันทึกรหัสผ่าน
                              },
                            ),
                            SizedBox(height: 10),
                            Center(
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formkey.currentState!.validate()) {
                                    // ตรวจสอบฟอร์ม
                                    formkey.currentState!
                                        .save(); // บันทึกข้อมูล
                                    try {
                                      await FirebaseAuth.instance
                                          .createUserWithEmailAndPassword(
                                        email: profile.email,
                                        password: profile.password,
                                      )
                                          .then((value) {
                                        formkey.currentState!
                                            .reset(); // ล้างข้อมูลในฟอร์ม
                                        Fluttertoast.showToast(
                                          msg:
                                              "สร้างบัญชีเรียบร้อยแล้ว", // แสดงข้อความสำเร็จ
                                          gravity: ToastGravity.BOTTOM,
                                        );
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => Gender(
                                                email: profile
                                                    .email), // ไปยังหน้ากำหนดเพศ
                                          ),
                                        );
                                      });
                                    } on FirebaseAuthException catch (e) {
                                      // จัดการข้อผิดพลาด
                                      String error =
                                          e.message ?? "เกิดข้อผิดพลาด";
                                      if (e.code == "email-already-in-use") {
                                        error = "อีเมลนี้ถูกใช้งานแล้ว";
                                      } else if (e.code == "weak-password") {
                                        error =
                                            "รหัสต้องมีความยาว 6 ตัวอักษรขึ้นไป";
                                      }
                                      Fluttertoast.showToast(
                                        msg: error, // แสดงข้อความข้อผิดพลาด
                                        gravity: ToastGravity.CENTER,
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor:
                                      const Color.fromARGB(255, 0, 0, 0),
                                  backgroundColor:
                                      Color.fromARGB(255, 189, 255, 217),
                                  minimumSize:
                                      Size(double.infinity, 50), // ขนาดปุ่ม
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        10), // มุมปุ่มโค้ง
                                  ),
                                ),
                                child: Text("ยืนยัน",
                                    style: TextStyle(
                                        fontSize: 18)), // ข้อความในปุ่ม
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: _registerWithGoogle,
                                icon: Icon(Icons.login),
                                label: Text('Register ด้วย Google'),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return Scaffold(
          // กรณี Firebase ยังโหลดไม่เสร็จ
          appBar: AppBar(title: Text("Error")),
          body: Center(child: CircularProgressIndicator()), // แสดงวงกลมโหลด
        );
      },
    );
  }
}
