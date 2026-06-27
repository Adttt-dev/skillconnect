import 'package:flutter/material.dart';
import 'package:skillconnect/screens/splash/splash.dart';
import 'package:skillconnect/screens/auth/login_screen.dart';
import 'package:skillconnect/screens/auth/register_screen.dart';
import 'package:skillconnect/screens/dashboard/main.dart';
import 'package:skillconnect/screens/courses/list_screen.dart';
import 'package:skillconnect/screens/courses/detail_screen.dart';
import 'package:skillconnect/screens/courses/recommendation_screen.dart';
import 'package:skillconnect/screens/lessons/lessons_screen.dart';
import 'package:skillconnect/screens/courses/my_courses_screen.dart';
import 'package:skillconnect/screens/certificates/certificates_screen.dart';
import 'package:skillconnect/screens/payment/payment_screen.dart';
import 'package:skillconnect/screens/payment/history_screen.dart';
import 'package:skillconnect/screens/notes/notes_screen.dart';
import 'package:skillconnect/screens/notes/add_note_screen.dart';
import 'package:skillconnect/screens/notes/edit_note_screen.dart';
import 'package:skillconnect/screens/profile/profile_screen.dart';
import 'package:skillconnect/screens/profile/edit_profile_screen.dart';
import 'package:skillconnect/models/note_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String courseList = '/courses';
  static const String courseDetail = '/course-detail';
  static const String recommendation = '/recommendation';
  static const String lesson = '/lesson';
  static const String myCourses = '/my-courses';
  static const String certificates = '/certificates';
  static const String payment = '/payment';
  static const String paymentHistory = '/payment-history';
  static const String notes = '/notes';
  static const String addNote = '/add-note';
  static const String editNote = '/edit-note';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case main:
        return MaterialPageRoute(builder: (_) => const MainScreen());

      case courseList:
        return MaterialPageRoute(builder: (_) => const CourseListScreen());

      case recommendation:
        return MaterialPageRoute(builder: (_) => const RecommendationScreen());

      case courseDetail:
        final courseId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => CourseDetailScreen(courseId: courseId),
        );

      case lesson:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => LessonScreen(
            lessonId: args['lessonId'],
            courseId: args['courseId'],
          ),
        );

      case myCourses:
        return MaterialPageRoute(builder: (_) => const MyCoursesScreen());

      case certificates:
        return MaterialPageRoute(builder: (_) => const CertificateScreen());

      case payment:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PaymentScreen(
            courseId: args['courseId'],
            courseTitle: args['courseTitle'],
            coursePrice: args['coursePrice'],
          ),
        );

      case paymentHistory:
        return MaterialPageRoute(
            builder: (_) => const PaymentHistoryScreen());

      case notes:
        return MaterialPageRoute(builder: (_) => const NotesScreen());

      case addNote:
        return MaterialPageRoute(builder: (_) => const AddNoteScreen());

      case editNote:
        final note = settings.arguments as NoteModel;
        return MaterialPageRoute(
          builder: (_) => EditNoteScreen(note: note),
        );

      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case editProfile:
        return MaterialPageRoute(
            builder: (_) => const EditProfileScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Halaman tidak ditemukan')),
          ),
        );
    }
  }
}