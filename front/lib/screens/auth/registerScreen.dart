import 'package:Sirkula/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/auth_services.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../beranda.dart';
import 'loginScreen.dart';

class registerScreen extends StatefulWidget {
  const registerScreen({super.key});

  @override
  State<registerScreen> createState() => _registerScreenState();
}

class _registerScreenState extends State<registerScreen> {
  bool isPasswordVisible = false;
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _auth = auth_services();
  bool _loading = false;

  Future<void> _register() async {
    setState(() => _loading = true);
    try {
      await _auth.register(_username.text.trim(), _email.text.trim(), _password.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil, silakan login')),
      );
      Navigator.pop(context); // kembali ke halaman login
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              // physics: NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 60),
                      Image.asset(
                        'assets/images/sirkula.png',
                        width: 70,
                        height: 70,
                      ),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'Selamat datang',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('sudah mempunyai akun ? '),
                          GestureDetector(
                            child: const Text(
                              'Login disini',
                              style: TextStyle(
                                color: Color.fromARGB(255, 36, 104, 4),
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      Column(
                        spacing: 24,
                        children: [
                          Container(
                            // width: 348,
                            // height: 60,
                            child: Column(
                              spacing: 24,
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      child: Text(
                                        'Username :',
                                        style: TextStyle(
                                          color: const Color(0xFF646363),
                                          fontSize: 12,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                          height: 1.83,
                                        ),
                                      ),
                                    ),
                                    TextFormField(
                                      // obscureText: !isPasswordVisible,
                                      controller: _username,
                                      decoration: InputDecoration(
                                        // labelText: 'Username',
                                        hintText: 'masukkan username anda',
                                        hintStyle: TextStyle(
                                          color: Colors.black.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color.fromARGB(
                                              255,
                                              90,
                                              89,
                                              89,
                                            ).withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      child: Text(
                                        'email :',
                                        style: TextStyle(
                                          color: const Color(0xFF646363),
                                          fontSize: 12,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                          height: 1.83,
                                        ),
                                      ),
                                    ),
                                    TextFormField(
                                      // obscureText: !isPasswordVisible,
                                      keyboardType: TextInputType.emailAddress,
                                      controller: _email,
                                      decoration: InputDecoration(
                                        // labelText: 'Username',
                                        hintText: 'masukkan email anda',
                                        hintStyle: TextStyle(
                                          color: Colors.black.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color.fromARGB(
                                              255,
                                              90,
                                              89,
                                              89,
                                            ).withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      child: Text(
                                        'Password :',
                                        style: TextStyle(
                                          color: const Color(0xFF646363),
                                          fontSize: 12,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                          height: 1.83,
                                        ),
                                      ),
                                    ),
                                    TextFormField(
                                      obscureText: !isPasswordVisible,
                                      controller: _password,
                                      decoration: InputDecoration(
                                        // labelText: 'Username',
                                        hintText: 'masukkan password anda',
                                        hintStyle: TextStyle(
                                          color: Colors.black.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color.fromARGB(
                                              255,
                                              90,
                                              89,
                                              89,
                                            ).withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 150),

                      Column(
                        spacing: 16,
                        children: [
                          SizedBox(
                            width: 262,
                            height: 51,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _register,
                              // () {
                              //   Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //       builder: (context) => homesirkula(),
                              //     ),
                              //   );
                              // },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  49,
                                  144,
                                  5,
                                ),
                              ),
                              child: const Text(
                                "Daftar",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          Text("atau masuk dengan", style: TextStyle()),
                          Row(
                            spacing: 24,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => homesirkula(),
                                    ),
                                  );
                                },
                                icon: SvgPicture.asset(
                                  'assets/images/Google_logo.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => homesirkula(),
                                    ),
                                  );
                                },
                                icon: SvgPicture.asset(
                                  'assets/images/facebook.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LoginScreen(),
                                    ),
                                  );
                                },
                                icon: SvgPicture.asset(
                                  'assets/images/apple.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
