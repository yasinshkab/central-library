import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:bookss/models/thesis.dart';
import 'package:bookss/core/thesis_api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReadyPaperController extends GetxController {
  final TextEditingController thetextcontroller = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var foundThesis = Rxn<Thesis>();
  var loading = false.obs;
  var readypaper = <Thesis>[].obs;

  Future<void> search(context) async {
    if (!formKey.currentState!.validate()) {
      foundThesis.value = null;
      readypaper.clear();
      return;
    }
    final query = thetextcontroller.text.trim();
    loading.value = true;
    foundThesis.value = null;
    readypaper.clear();

    try {
      final api = ThesisApiService();
      final theses = await api.readyPaperSearch(query);
      print('HeadlinePage: API returned \\${theses.length} theses');
      readypaper.assignAll(theses);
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
                      readypaper.isNotEmpty
                          ? 'تم العثور على معاملات لهذا المؤلف'
                          : 'لم بتم  العثور على معاملات لهذا المؤلف',

                  contentType:
                      readypaper.isNotEmpty
                          ? ContentType.success
                          : ContentType.failure,
                ),
              ),
            ),
          ),
          duration: const Duration(seconds: 5),
        ),
      );

      print('HeadlinePage: similar theses count = \\${readypaper.length}');
    } catch (e) {
      foundThesis.value = null;
      readypaper.clear();
    } finally {
      loading.value = false;
    }
  }
}
