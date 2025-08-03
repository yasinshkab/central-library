import 'package:bookss/models/thesis.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePageController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  // Add controllers for university and specialization autocomplete fields
  final TextEditingController universityController = TextEditingController();
  TextEditingController specializationController = TextEditingController();
  List<Thesis> searchResults = [];
  University? selectedUniversity;
  Specialization? selectedSpecialization;
  String? searchWarning;
  String searchMode = 'title';
  String degreeType = 'Master';

  List<Specialization> filteredSpecializations = [];
  Future<void> mainsearch(context) async {}
  // Add your home page logic and observables here
}
