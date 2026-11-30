import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/student.dart';

class Profile {
  String? name;
  String? courseAndSection;
  int? age;
  String? hobby;
  double? height;
  bool? isStudent;
  int color;
  String picture;
  String? studentId;
  String? email;
  String? yearLevel;
  String? favoriteSubject;
  bool isNotHidden;

  Profile({
    this.name,
    this.courseAndSection,
    this.age,
    this.hobby,
    required this.height,
    required this.isStudent,
    required this.color,
    required this.picture,
    this.studentId,
    this.email,
    this.yearLevel,
    this.favoriteSubject,
    this.isNotHidden = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'courseAndSection': courseAndSection,
      'age': age,
      'hobby': hobby,
      'height': height,
      'isStudent': isStudent,
      'color': color,
      'picture': picture,
      'studentId': studentId,
      'email': email,
      'yearLevel': yearLevel,
      'favoriteSubject': favoriteSubject,
      'isNotHidden': isNotHidden,
    };
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String?,
      courseAndSection: json['courseAndSection'] as String?,
      age: (json['age'] as num?)?.toInt(),
      hobby: json['hobby'] as String?,
      height: (json['height'] as num?)?.toDouble(),
      isStudent: json['isStudent'] as bool?,
      color: (json['color'] as num?)?.toInt() ?? 0xFF315C8C,
      picture: json['picture'] as String? ?? 'assets/unknown.png',
      studentId: json['studentId'] as String?,
      email: json['email'] as String?,
      yearLevel: json['yearLevel'] as String?,
      favoriteSubject: json['favoriteSubject'] as String?,
      isNotHidden: json['isNotHidden'] as bool? ?? true,
    );
  }
}

List<Profile> profiles = [
  Profile(
    name: 'Name:JEO ONG ko?',
    hobby: 'Hobby: Sleeping',
    height: 5.8399,
    isStudent: true,
    color: 0xFF1E3A5F,
    picture: 'assets/shh.jpg',
    studentId: '2026-0001',
    email: 'carl@puti.com',
    favoriteSubject: 'Astronomy',
    isNotHidden: true,
  ),
  Profile(
    name: 'Name: Anthony Josh Moreno',
    courseAndSection: 'Course And Section: BSIT-3',
    age: 300,
    height: 5.4,
    isStudent: true,
    color: 0xFF155E63,
    picture: 'assets/tonikss.jpg',
    studentId: '2026-0002',
    email: 'anthony@example.com',
    favoriteSubject: 'Dismissal',
    isNotHidden: true,
  ),
  Profile(
    name: 'Name: Armanes Christian Artajo',
    hobby: 'Hobby: Playing Hearts ni zelon',
    height: 5.8,
    isStudent: true,
    color: 0xFF245B45,
    picture: 'assets/manes.jpg',
    studentId: '2026-0003',
    email: 'armanes@puti.com',
    favoriteSubject: 'Recess',
    isNotHidden: true,
  ),
  Profile(
    name: 'Name: Krylle Jane Racaza',
    courseAndSection: 'Course And Section: BSIT-3C',
    hobby: 'Hobby: Sleeping',
    height: 5.2,
    isStudent: true,
    color: 0xFF7A263A,
    picture: 'assets/karil.jpg',
    studentId: '2026-0004',
    email: 'racaza@puti.com',
    favoriteSubject: 'Break',
    isNotHidden: true,
  ),
  Profile(
    name: 'Name: Keith Lopez',
    courseAndSection: 'Course And Section: BSIT-3',
    age: 20,
    hobby: 'Hobby: Scatter',
    height: 5.11,
    isStudent: true,
    color: 0xFFA52A2A,
    picture: 'assets/Keith.jpg',
    studentId: '2026-0006',
    email: 'Lopez@puti.com',
    favoriteSubject: 'Scatter',
    isNotHidden: true,
  ),
];

class InteractiveFavButton extends StatefulWidget {
  const InteractiveFavButton({
    super.key,
    required this.profile,
  });

  final Profile profile;

  @override
  State<InteractiveFavButton> createState() =>
      _InteractiveFavButtonState();
}

class _InteractiveFavButtonState extends State<InteractiveFavButton> {
  bool isFavorite = false;
  bool isActive = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () {
            setState(() {
              isFavorite = !isFavorite;
            });
          },
          child: isFavorite
              ? const Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 24,
                  semanticLabel: 'Red Color for Favorite',
                )
              : const Icon(
                  Icons.favorite_border,
                  color: Colors.red,
                  size: 24,
                  semanticLabel: 'Not red, Not Favorite',
                ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            setState(() {
              isActive = !isActive;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isActive ? Colors.green.shade900 : Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          child: Text(
            isActive ? 'Active' : 'Inactive',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/student-details',
              arguments: widget.profile,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          child: const Text(
            'See Detail',
            style: TextStyle(color: Colors.black),
          ),
        ),
      ],
    );
  }
}

class Profiles extends StatefulWidget {
  const Profiles({super.key});

  @override
  State<Profiles> createState() => _ProfileState();
}

class _ProfileState extends State<Profiles> {
  bool isLoading = true;
  bool canProceed = false;

  @override
  void initState() {
    super.initState();
    loadSavedStudents();
  }

  // Save the whole list so edits and deletions are saved too
  Future<void> saveProfiles() async {
    final prefs = await SharedPreferences.getInstance();

    final savedProfiles = profiles
        .map((profile) => jsonEncode(profile.toJson()))
        .toList();

    await prefs.setStringList('saved_profiles_v1', savedProfiles);
  }

  // Load saved profiles when this screen opens
  Future<void> loadSavedStudents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRecords = prefs.getStringList('saved_profiles_v1');

      // If there are saved records, use them instead of the default list
      if (savedRecords != null) {
        final savedProfiles = savedRecords.map((record) {
          final decoded = jsonDecode(record) as Map<String, dynamic>;
          return Profile.fromJson(decoded);
        }).toList();

        if (!mounted) return;

        setState(() {
          profiles
            ..clear()
            ..addAll(savedProfiles);
        });
      }
    } catch (e) {
      debugPrint('Error loading saved profiles: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddStudent() async {
    debugPrint('Opening Add Student Screen...');

    try {
      final newStudent = await Navigator.pushNamed<Student>(
        context,
        '/add-student',
        arguments:
            profiles.map((profile) => profile.studentId ?? '').toList(),
      );

      if (!mounted || newStudent == null) return;

      setState(() {
        profiles.add(
          Profile(
            name: newStudent.fullName,
            courseAndSection: newStudent.course,
            height: 0,
            isStudent: true,
            color: 0xFF315C8C,
            picture: 'assets/unknown.png',
            studentId: newStudent.studentId,
            email: newStudent.email,
            yearLevel: newStudent.yearLevel,
          ),
        );
      });

      await saveProfiles();

      debugPrint('Student added successfully');
    } catch (e, stackTrace) {
      debugPrint('Error opening Add Student Screen: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Widget profilesOfEachUser(Profile profile) {
    return SizedBox(
      width: 350,
      height: 550,
      child: profile.isNotHidden
          ? GestureDetector(
              onTap: () {
                debugPrint('Profile tapped');
              },
              child: Card(
                color: Color(profile.color),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundImage: AssetImage(profile.picture),
                    ),
                    Text(
                      profile.name ?? 'Name Unknown',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      profile.courseAndSection ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    if (profile.yearLevel != null)
                      Text(
                        'Year Level: ${profile.yearLevel}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    Text(
                      profile.age?.toString() ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      profile.hobby ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      profile.studentId ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      profile.email ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      profile.favoriteSubject ?? 'Not Provided',
                      style: const TextStyle(color: Colors.white),
                    ),
                    InteractiveFavButton(profile: profile),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.white,
                      ),
                      onPressed: () async {
                        setState(() {
                          profiles.remove(profile);
                        });

                        await saveProfiles();
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.hide_image,
                        color: Colors.grey,
                      ),
                      onPressed: () async {
                        setState(() {
                          profile.isNotHidden = !profile.isNotHidden;
                        });

                        await saveProfiles();
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        final nameController =
                            TextEditingController(text: profile.name);
                        final hobbyController =
                            TextEditingController(text: profile.hobby);
                        final favsubController =
                            TextEditingController(
                          text: profile.favoriteSubject,
                        );

                        showDialog(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: const Text('Edit Student'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    controller: nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Name',
                                    ),
                                  ),
                                  TextField(
                                    controller: hobbyController,
                                    decoration: const InputDecoration(
                                      labelText: 'Hobby',
                                    ),
                                  ),
                                  TextField(
                                    controller: favsubController,
                                    decoration: const InputDecoration(
                                      labelText: 'Favorite Subject',
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext);
                                  },
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    setState(() {
                                      profile.name = nameController.text;
                                      profile.hobby = hobbyController.text;
                                      profile.favoriteSubject =
                                          favsubController.text;
                                    });

                                    await saveProfiles();

                                    if (dialogContext.mounted) {
                                      Navigator.pop(dialogContext);
                                    }
                                  },
                                  child: const Text('Save'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            )
          : IconButton(
              icon: const Icon(
                Icons.no_encryption_gmailerrorred_outlined,
                color: Colors.grey,
              ),
              onPressed: () async {
                setState(() {
                  profile.isNotHidden = !profile.isNotHidden;
                });

                await saveProfiles();
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    profiles.sort(
      (a, b) => (a.name ?? '').compareTo(b.name ?? ''),
    );

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      appBar: AppBar(
        title: const Text('Doggie Profiles'),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: !canProceed
          ? Center(
              child: Column(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                  ),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        canProceed = true;
                      });
                    },
                    child: const Text('Proceed'),
                  ),
                ],
              ),
            )
          : profiles.isEmpty
              ? const Center(
                  child: Text(
                    'No students found.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: profiles.length,
                  itemBuilder: (context, index) {
                    return profilesOfEachUser(profiles[index]);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddStudent,
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add),
      ),
    );
  }
}