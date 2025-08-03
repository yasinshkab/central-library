import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:bookss/models/thesis.dart';
import 'package:bookss/services/thesis_api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReservedTitlesController extends GetxController {
  final TextEditingController thetextcontroller = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var foundThesis = Rxn<Thesis>();
  var result = ''.obs;
  var loading = false.obs;
  var similarTheses = <Thesis>[].obs;
  var lastPage = RxnInt();
  var currentPage = RxnInt();
  Future<void> search(context) async {
    if (!formKey.currentState!.validate()) {
      result.value = '';
      foundThesis.value = null;
      similarTheses.clear();
      return;
    }
    final query = thetextcontroller.text.trim();
    loading.value = true;
    result.value = '';
    foundThesis.value = null;
    similarTheses.clear();
    lastPage.value = null;
    currentPage.value = null;
    try {
      final api = ThesisApiService();
      final theses = await api.reservedTitlesSerch(query);
      print('HeadlinePage: API returned \\${theses.length} theses');
      final exact =
          theses.where((thesis) => thesis.title.trim() == query).toList();
      print('HeadlinePage: exact matches found = \\${exact.length}');
      if (exact.isNotEmpty) {
        foundThesis.value = exact.first;
        result.value = 'العنوان موجود في قاعدة البيانات:';
        similarTheses.clear();
      } else {
        foundThesis.value = null;
        result.value = 'العنوان غير موجود ويمكنك استخدامه.';
        similarTheses.assignAll(theses);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          behavior: SnackBarBehavior.floating,
          content: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 0),
              child: Material(
                color: Colors.transparent,
                child: AwesomeSnackbarContent(
                  title: 'نتيجة البحث',
                  message:
                      exact.isNotEmpty
                          ? 'العنوان محجوز بالفعل.'
                          : 'العنوان غير محجوز ويمكنك استخدامه.',
                  contentType:
                      exact.isNotEmpty
                          ? ContentType.warning
                          : ContentType.success,
                ),
              ),
            ),
          ),
          duration: const Duration(seconds: 5),
        ),
      );

      print('HeadlinePage: similar theses count = \\${similarTheses.length}');
    } catch (e) {
      result.value = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
      foundThesis.value = null;
      similarTheses.clear();
      lastPage.value = null;
      currentPage.value = null;
    } finally {
      loading.value = false;
    }
  }
}
