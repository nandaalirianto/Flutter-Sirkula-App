import 'package:Sirkula/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../services/auth_services.dart';

import 'package:provider/provider.dart';

import '../../services/session.dart';

// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../beranda.dart';
import 'registerScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isPasswordVisible = false;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = auth_services();
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().login(
        _email.text.trim(),
        _password.text,
      );
      // await SessionService.simpan(user); // simpan sesi di HP
      // if (!mounted) return;
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (_) => homesirkula()),
      // );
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
                          Text('belum mempunyai akun ? '),
                          GestureDetector(
                            child: const Text(
                              'Register disini',
                              style: TextStyle(
                                color: Color.fromARGB(255, 36, 104, 4),
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const registerScreen(),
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
                                        'Email :',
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
                                      controller: _email,
                                      decoration: InputDecoration(
                                        // labelText: 'Username',
                                        hintText: 'masukkan Email anda',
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
                              onPressed: _loading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  49,
                                  144,
                                  5,
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Masuk",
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Fitur belum tersedia'),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Fitur belum tersedia'),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Fitur belum tersedia'),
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
