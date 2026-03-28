import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Attendance App",
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: CombinedLoginScreen(),
    );
  }
}

//////////////////////////////////////
// COMBINED LOGIN SCREEN
//////////////////////////////////////
class CombinedLoginScreen extends StatelessWidget {
  const CombinedLoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isWide = media.size.width > 800;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Attendance App",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Expanded(child: TeacherLoginCard()),
                            SizedBox(width: 16),
                            Expanded(child: StudentLoginCard()),
                          ],
                        )
                      : Column(
                          children: const [
                            TeacherLoginCard(),
                            SizedBox(height: 16),
                            StudentLoginCard(),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////
// TEACHER LOGIN CARD
//////////////////////////////////////
class TeacherLoginCard extends StatefulWidget {
  const TeacherLoginCard({Key? key}) : super(key: key);

  @override
  State<TeacherLoginCard> createState() => _TeacherLoginCardState();
}

class _TeacherLoginCardState extends State<TeacherLoginCard> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _loginTeacher() async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final uid = cred.user!.uid;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists || userDoc.data()?['role'] != 'teacher') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Not authorized as teacher")),
        );
        await FirebaseAuth.instance.signOut();
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AttendanceDetailsPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Teacher login failed: $e")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school, size: 48, color: Colors.blue),
            const SizedBox(height: 8),
            const Text(
              "Teacher Login",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _loginTeacher,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Login"),
              ),
            ),
            const SizedBox(height: 8),
            const Text("Welcome back 👋"),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////
// STUDENT LOGIN CARD
//////////////////////////////////////
class StudentLoginCard extends StatefulWidget {
  const StudentLoginCard({Key? key}) : super(key: key);

  @override
  State<StudentLoginCard> createState() => _StudentLoginCardState();
}

class _StudentLoginCardState extends State<StudentLoginCard> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _loginStudent() async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final uid = cred.user!.uid;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists || userDoc.data()?['role'] != 'student') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Not authorized as student")),
        );
        await FirebaseAuth.instance.signOut();
        return;
      }

      final data = userDoc.data()!;
      final rollNo = data['rollNo']?.toString() ?? "";

      if (rollNo.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No roll number found for student")),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StudentAttendanceViewPage(rollNo: rollNo),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Student login failed: $e")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school_outlined, size: 48, color: Colors.blue),
            const SizedBox(height: 8),
            const Text(
              "Student Login",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _loginStudent,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Login"),
              ),
            ),
            const SizedBox(height: 8),
            const Text("Welcome back 👋"),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////
// TEACHER: ATTENDANCE DETAILS PAGE
//////////////////////////////////////
class AttendanceDetailsPage extends StatefulWidget {
  @override
  _AttendanceDetailsPageState createState() => _AttendanceDetailsPageState();
}

class _AttendanceDetailsPageState extends State<AttendanceDetailsPage> {
  DateTime selectedDate = DateTime.now();
  String? selectedSubject;
  int? selectedPeriod;

  final List<String> subjects = [
    "Java",
    "Flutter Fundamentals",
    "Data Mining",
    "Advance Data Structures",
    "MERN Stack",
    "Discrete Mathematics",
  ];

  final List<int> periods = [1, 2, 3, 4, 5, 6];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Details"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "View Attendance History",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AttendancePage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const CombinedLoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Date", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 5),
            InkWell(
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Select Subject", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 5),
            DropdownButton<String>(
              value: selectedSubject,
              hint: const Text("Choose Subject"),
              isExpanded: true,
              items: subjects
                  .map((sub) => DropdownMenuItem(value: sub, child: Text(sub)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedSubject = val;
                });
              },
            ),
            const SizedBox(height: 20),
            const Text("Select Period", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 5),
            DropdownButton<int>(
              value: selectedPeriod,
              hint: const Text("Choose Period"),
              isExpanded: true,
              items: periods
                  .map(
                    (p) => DropdownMenuItem(value: p, child: Text("Period $p")),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedPeriod = val;
                });
              },
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  if (selectedSubject == null || selectedPeriod == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select subject & period"),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StudentPage(
                        date: selectedDate,
                        subject: selectedSubject!,
                        period: selectedPeriod!,
                      ),
                    ),
                  );
                },
                child: const Text("Proceed to Attendance"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////
// TEACHER: STUDENT ATTENDANCE MARKING
//////////////////////////////////////
class StudentPage extends StatefulWidget {
  final DateTime date;
  final String subject;
  final int period;

  StudentPage({
    required this.date,
    required this.subject,
    required this.period,
  });

  @override
  _StudentPageState createState() => _StudentPageState();
}

class _StudentPageState extends State<StudentPage> {
  Map<String, String> attendanceData = {};

  Stream<QuerySnapshot> getStudents() {
    return FirebaseFirestore.instance.collection('students').snapshots();
  }

  Future submitAttendance() async {
    if (attendanceData.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Select attendance first")));
      return;
    }

    for (var entry in attendanceData.entries) {
      await FirebaseFirestore.instance.collection('attendance').add({
        'studentId': entry.key,
        'status': entry.value,
        'date': Timestamp.fromDate(widget.date),
        'subject': widget.subject,
        'period': widget.period,
      });
    }

    attendanceData.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Attendance posted successfully ✅"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void selectAllPresent(List<QueryDocumentSnapshot> students) {
    setState(() {
      attendanceData.clear();
      for (var doc in students) {
        var data = doc.data() as Map<String, dynamic>;
        String roll = data['rollNo']?.toString() ?? "";
        if (roll.isNotEmpty) {
          attendanceData[roll] = "Present";
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${widget.subject} - Period ${widget.period} "
          "(${widget.date.day}-${widget.date.month}-${widget.date.year})",
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "View Attendance History",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AttendancePage()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: submitAttendance,
        child: const Icon(Icons.check),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getStudents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(child: Text("No Students Found"));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () => selectAllPresent(students),
                      child: const Text("Select All Present"),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    var data = students[index].data() as Map<String, dynamic>;

                    String name = data['name'] ?? "No Name";
                    String roll = data['rollNo']?.toString() ?? "No Roll";

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(name),
                        subtitle: Text("Roll No: $roll"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ChoiceChip(
                              label: const Text("P"),
                              selected: attendanceData[roll] == "Present",
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    attendanceData[roll] = "Present";
                                  } else {
                                    attendanceData.remove(roll);
                                  }
                                });
                              },
                              selectedColor: Colors.green,
                            ),
                            const SizedBox(width: 5),
                            ChoiceChip(
                              label: const Text("A"),
                              selected: attendanceData[roll] == "Absent",
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    attendanceData[roll] = "Absent";
                                  } else {
                                    attendanceData.remove(roll);
                                  }
                                });
                              },
                              selectedColor: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

//////////////////////////////////////
// COMMON: ATTENDANCE HISTORY PAGE
//////////////////////////////////////
class AttendancePage extends StatelessWidget {
  Stream<QuerySnapshot> getAttendance() {
    return FirebaseFirestore.instance
        .collection('attendance')
        .orderBy('date', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance History")),
      body: StreamBuilder<QuerySnapshot>(
        stream: getAttendance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var records = snapshot.data!.docs;

          if (records.isEmpty) {
            return const Center(child: Text("No Attendance Data"));
          }

          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              var data = records[index].data() as Map<String, dynamic>;

              DateTime date;
              var rawDate = data['date'];
              if (rawDate is Timestamp) {
                date = rawDate.toDate();
              } else if (rawDate is String) {
                date = DateTime.parse(rawDate);
              } else {
                date = DateTime.now();
              }

              return ListTile(
                title: Text(
                  "Roll: ${data['studentId']} | "
                  "${data['subject']} | Period ${data['period']}",
                ),
                subtitle: Text("${date.day}-${date.month}-${date.year}"),
                trailing: Text(
                  data['status'],
                  style: TextStyle(
                    color: data['status'] == "Present"
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

//////////////////////////////////////
// STUDENT: MY ATTENDANCE VIEW + %
//////////////////////////////////////
class StudentAttendanceViewPage extends StatelessWidget {
  final String rollNo;

  StudentAttendanceViewPage({required this.rollNo});

  Stream<QuerySnapshot> getMyAttendance() {
    return FirebaseFirestore.instance
        .collection('attendance')
        .where('studentId', isEqualTo: rollNo)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Attendance ($rollNo)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const CombinedLoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getMyAttendance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var records = snapshot.data!.docs;

          if (records.isEmpty) {
            return Center(child: Text("No Attendance Records for $rollNo"));
          }

          int total = records.length;
          int present = records
              .where(
                (doc) =>
                    (doc.data() as Map<String, dynamic>)['status'] == 'Present',
              )
              .length;
          double percent = (present / total) * 100;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Roll No: $rollNo",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text("Present: $present / $total"),
                    const SizedBox(height: 4),
                    Text("Attendance: ${percent.toStringAsFixed(2)}%"),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    var data = records[index].data() as Map<String, dynamic>;

                    DateTime date;
                    var rawDate = data['date'];
                    if (rawDate is Timestamp) {
                      date = rawDate.toDate();
                    } else if (rawDate is String) {
                      date = DateTime.parse(rawDate);
                    } else {
                      date = DateTime.now();
                    }

                    return ListTile(
                      title: Text(
                        "${data['subject']} | Period ${data['period']}",
                      ),
                      subtitle: Text("${date.day}-${date.month}-${date.year}"),
                      trailing: Text(
                        data['status'],
                        style: TextStyle(
                          color: data['status'] == "Present"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
