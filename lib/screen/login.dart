import 'package:flutter/material.dart';
import 'package:cal_counting/screen/mainscreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:google_sign_in/google_sign_in.dart';

// นำเข้าห้องสมุดที่จำเป็นสำหรับการทำงาน เช่น Firebase, Fluttertoast, และตัวตรวจสอบฟอร์ม

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ฟังก์ชันเข้าสู่ระบบด้วย Google
  Future<void> _signInWithGoogle() async {
    try {
      await FirebaseAuth.instance.signOut();
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // ทำการเข้าสู่ระบบด้วย Firebase Authentication
        UserCredential userCredential =
            await _auth.signInWithCredential(credential);

        // นำผู้ใช้ไปยังหน้าหลักหลังจากเข้าสู่ระบบสำเร็จ
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                Mainscreen(userEmail: userCredential.user!.email ?? "No Email"),
          ),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString(),
        gravity: ToastGravity.CENTER,
      );
    }
  }

  // สร้าง key สำหรับจัดการฟอร์ม
  final formkey = GlobalKey<FormState>();

  // กำหนดการเชื่อมต่อ Firebase
  final Future<FirebaseApp> firebase = Firebase.initializeApp();

  // Controller สำหรับจัดการข้อมูลที่ผู้ใช้กรอกในช่องอีเมลและรหัสผ่าน
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ตัวแปรสำหรับจัดการการแสดง/ซ่อนรหัสผ่าน
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    // ใช้ FutureBuilder เพื่อตรวจสอบสถานะการเชื่อมต่อ Firebase
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // หากเกิดข้อผิดพลาดในการเชื่อมต่อ Firebase
          return Scaffold(
            appBar: AppBar(title: Text("Error")), // แสดงข้อความ Error บน AppBar
            body: Center(
                child: Text("${snapshot.error}")), // แสดงรายละเอียดข้อผิดพลาด
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          // หาก Firebase เชื่อมต่อสำเร็จแล้ว
          return Scaffold(
            body: Stack(
              children: [
                // พื้นหลังแบบ Gradient
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color.fromARGB(255, 1, 0, 56), // สีเริ่มต้น
                        Color.fromARGB(255, 0, 0, 0), // สีปลายทาง
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                // ฟอร์มเข้าสู่ระบบที่จัดอยู่ตรงกลาง
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 179, 179, 201)
                            .withOpacity(0.9), // สีพื้นหลังพร้อมความโปร่งใส
                        borderRadius:
                            BorderRadius.circular(25), // มุมโค้งของกล่อง
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26, // เงาสีดำบางๆ
                            blurRadius: 8,
                            offset: Offset(0, 4), // ระยะห่างของเงา
                          ),
                        ],
                      ),
                      child: Form(
                        key: formkey, // ผูก key กับฟอร์ม
                        child: Column(
                          mainAxisSize:
                              MainAxisSize.min, // ลดขนาดฟอร์มให้อยู่ตามเนื้อหา
                          children: [
                            Text(
                              "PBPA",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 0, 0, 0),
                              ), // ข้อความหัวเรื่อง
                            ),
                            SizedBox(height: 20), // ระยะห่างระหว่างองค์ประกอบ
                            // ช่องกรอกอีเมล
                            TextFormField(
                              controller: emailController, // ผูก Controller
                              decoration: InputDecoration(
                                labelText: "Email",
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(15), // มุมโค้ง
                                ),
                                prefixIcon: Icon(Icons.email), // ไอคอนอีเมล
                              ),
                              validator: MultiValidator([
                                RequiredValidator(
                                    errorText:
                                        "Please enter email"), // ตรวจสอบว่ากรอกหรือไม่
                                EmailValidator(
                                    errorText:
                                        "Invalid email"), // ตรวจสอบรูปแบบอีเมล
                              ]),
                              keyboardType: TextInputType
                                  .emailAddress, // กำหนดคีย์บอร์ดสำหรับอีเมล
                            ),
                            SizedBox(height: 20), // ระยะห่าง
                            // ช่องกรอกรหัสผ่าน
                            TextFormField(
                              controller: passwordController, // ผูก Controller
                              decoration: InputDecoration(
                                labelText: "Password",
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(15), // มุมโค้ง
                                ),
                                prefixIcon: Icon(Icons.lock), // ไอคอนรหัสผ่าน
                                suffixIcon: IconButton(
                                  icon: Icon(_obscureText
                                      ? Icons.visibility_off
                                      : Icons
                                          .visibility), // ไอคอนแสดง/ซ่อนรหัสผ่าน
                                  onPressed: () {
                                    setState(() {
                                      _obscureText =
                                          !_obscureText; // สลับสถานะแสดง/ซ่อนรหัสผ่าน
                                    });
                                  },
                                ),
                              ),
                              validator: RequiredValidator(
                                  errorText:
                                      "Please enter password"), // ตรวจสอบว่ากรอกหรือไม่
                              obscureText:
                                  _obscureText, // ซ่อนข้อความรหัสผ่านตามสถานะ
                            ),
                            SizedBox(height: 30), // ระยะห่าง
                            // ปุ่มเข้าสู่ระบบ
                            ElevatedButton(
                              onPressed: () async {
                                if (formkey.currentState!.validate()) {
                                  // หากฟอร์มถูกต้อง
                                  try {
                                    await FirebaseAuth.instance
                                        .signInWithEmailAndPassword(
                                      email: emailController
                                          .text, // รับค่าจากช่องกรอกอีเมล
                                      password: passwordController
                                          .text, // รับค่าจากช่องกรอกรหัสผ่าน
                                    )
                                        .then((userCredential) {
                                      // หากเข้าสู่ระบบสำเร็จ
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Mainscreen(
                                            userEmail: userCredential
                                                    .user!.email ??
                                                "No Email", // ส่งอีเมลผู้ใช้ไปหน้า Mainscreen
                                          ),
                                        ),
                                        (route) => false,
                                      );
                                    });
                                  } on FirebaseAuthException catch (e) {
                                    // หากเข้าสู่ระบบล้มเหลว
                                    Fluttertoast.showToast(
                                      msg: e.message ??
                                          "Login failed", // แสดงข้อความข้อผิดพลาด
                                      gravity:
                                          ToastGravity.CENTER, // กำหนดตำแหน่ง
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                    255, 35, 35, 36), // สีปุ่ม
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15), // มุมโค้ง
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 15), // ระยะขอบด้านใน
                                minimumSize: Size(300, 50), // ขนาดปุ่ม
                              ),
                              child: Text(
                                "เข้าสู่ระบบ",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: const Color.fromARGB(
                                      255, 248, 248, 248), // สีข้อความบนปุ่ม
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: _signInWithGoogle,
                                icon: Icon(Icons.login),
                                label: Text("Login ด้วย google"),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        // แสดงวงกลมโหลดข้อมูลขณะรอการเชื่อมต่อ Firebase
        return Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
