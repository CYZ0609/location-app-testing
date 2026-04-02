import 'package:flutter/material.dart';
// 确保这里的路径和你文件夹结构一致
import 'screens/home_screen.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // 这里的 title 是 App 在手机任务栏显示的名称
      title: 'Industrial Training Check-In',
      debugShowCheckedModeBanner: false, // 去掉右上角的 Debug 标志（可选）
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // 建议开启，UI 会更现代
      ),
      // 这里必须指向你的 HomeScreen，并传入标题
      home: const HomeScreen(title: 'Industrial Training Check-In'),
    );
  }
}