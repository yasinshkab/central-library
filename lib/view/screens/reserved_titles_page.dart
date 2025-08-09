import 'package:bookss/controllers/reserved_titles.dart';
import 'package:bookss/core/utils/input_decorations.dart';
import 'package:bookss/view/widgets/massage_card.dart';
import 'package:flutter/material.dart';
import 'package:bookss/view/widgets/similar_thesis_card.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class ReservedTitlePage extends StatefulWidget {
  const ReservedTitlePage({super.key});

  @override
  State<ReservedTitlePage> createState() => _ReservedTitlePageState();
}

class _ReservedTitlePageState extends State<ReservedTitlePage> {
  ReservedTitlesController controller = Get.put(ReservedTitlesController());

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              collapsedHeight: 72,
              pinned: true,
              expandedHeight: MediaQuery.of(context).size.height * 0.35,
              backgroundColor: const Color(0xFF2563FF),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  final percent = ((constraints.maxHeight - kToolbarHeight) /
                          (MediaQuery.of(context).size.height * 0.32 -
                              kToolbarHeight))
                      .clamp(0.0, 1.0);
                  return ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    child: Stack(
                      children: [
                        SvgPicture.asset(
                          'assets/Sprinkle (1).svg',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          alignment: Alignment.topCenter,
                        ),
                        Positioned(
                          top: 36,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'ابحث عن عنوان رسالة بحثية',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 26,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 80,
                          left: 0,
                          right: 0,
                          child: Opacity(
                            opacity: percent,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 20,
                              ),
                              child: Form(
                                key: controller.formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'أدخل عنوان الرسالة للبحث في قاعدة بيانات المكتبة الوطنية',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 32),
                                    TextFormField(
                                      controller: controller.thetextcontroller,
                                      textDirection: TextDirection.rtl,
                                      decoration:
                                          AppInputDecorations.searchField(
                                            hintText: 'عنوان الرسالة البحثية',
                                          ),

                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().length < 10) {
                                          return 'يجب إدخال أكثر من 10 أحرف للبحث';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    Obx(
                                      () => ElevatedButton(
                                        onPressed:
                                            controller.loading.value
                                                ? null
                                                : () {
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                  controller.search(context);
                                                },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0xFF2563FF),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                        ),
                                        child:
                                            controller.loading.value
                                                ? const SizedBox(
                                                  width: 24,
                                                  height: 24,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                                : const Text('بحث'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (controller.foundThesis.value != null ||
                          controller.similarTheses.isNotEmpty)
                        themassagecard(controller: controller),
                      if (controller.foundThesis.value != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: SimilarThesisCard(
                            thesis: controller.foundThesis.value!,
                          ),
                        ),
                      if (controller.foundThesis.value == null &&
                          controller.similarTheses.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'عناوين مشابهة:',
                                style: TextStyle(
                                  color: Color(0xFF2563FF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 40.0),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: controller.similarTheses.length,
                                  itemBuilder: (context, index) {
                                    final thesis =
                                        controller.similarTheses[index];
                                    return SimilarThesisCard(thesis: thesis);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
