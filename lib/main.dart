import 'package:edusync/global/root.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


// const baseUrl = 'http://127.0.0.1:8000/api';
const baseUrl = 'https://schapp.shop/api';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const RootApp());
}