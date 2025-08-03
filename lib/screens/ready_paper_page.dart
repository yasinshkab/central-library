import 'package:bookss/controllers/ready_paper.dart';
import 'package:flutter/material.dart';
import 'package:bookss/widgets/similar_thesis_card.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class ReadyPaperPage extends StatefulWidget {
  const ReadyPaperPage({super.key});

  @override
  State<ReadyPaperPage> createState() => _ReadyPaperPageState();
}

class _ReadyPaperPageState extends State<ReadyPaperPage> {
  ReadyPaperController controller = Get.put(ReadyPaperController());

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight:
                  MediaQuery.of(context).size.height *
                  0.31, // taller when expanded
              collapsedHeight:
                  80, // taller when collapsed (default is kToolbarHeight)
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
                          (MediaQuery.of(context).size.height * 0.42 -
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
                              'المعاملات الجاهزة',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 26,
                              ),
                            ),
                          ),
                        ),
                        // Only show the search field when expanded
                        if (percent > 0.15)
                          Positioned(
                            top: 80,
                            left: 0,
                            right: 0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              child: Form(
                                key: controller.formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'أدخل إسم الباحث بدقة للبحث في قاعدة بيانات المكتبة الوطنية',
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
                                      decoration: InputDecoration(
                                        hintText: ' أدخل إسم الباحث',
                                        prefixIcon: const Icon(Icons.search),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide(
                                            color: Color(0xFF2563FF),
                                            width: 2,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                            width: 1.5,
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                            width: 1.5,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor:
                                            Colors.white, // Always pure white
                                        errorStyle: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 18,
                                              horizontal: 16,
                                            ),
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().length < 5) {
                                          return 'يجب إدخال أكثر من 8 أحرف للبحث';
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
                          controller.readypaper.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color:
                                controller.foundThesis.value == null
                                    ? const Color(0xFF43A047).withOpacity(
                                      0.15,
                                    ) // less saturated green
                                    : const Color(0xFFFFA000).withOpacity(
                                      0.15,
                                    ), // less saturated amber/brown
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                controller.foundThesis.value == null
                                    ? Icons.check_circle_outline
                                    : Icons.warning_amber_rounded,
                                color:
                                    controller.foundThesis.value == null
                                        ? const Color(0xFF43A047) // dark green
                                        : const Color(0xFFFFA000), // dark amber
                                size: 24,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  controller.foundThesis.value == null
                                      ? 'تم العثور على معاملات لهذا المؤلف'
                                      : 'لم بتم  العثور على معاملات لهذا المؤلف',
                                  style: TextStyle(
                                    color:
                                        controller.foundThesis.value == null
                                            ? const Color(
                                              0xFF388E3C,
                                            ) // text green
                                            : const Color(
                                              0xFF6D4C1B,
                                            ), // text amber/brown
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // if (controller.foundThesis.value != null)
                      //   SimilarThesisCard(
                      //     thesis: controller.foundThesis.value!,
                      //   ),
                      if (
                      // controller.foundThesis.value == null &&
                      controller.readypaper.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // const Text(
                            //   'عناوين مشابهة:',
                            //   style: TextStyle(
                            //     color: Color(0xFF2563FF),
                            //     fontWeight: FontWeight.bold,
                            //     fontSize: 18,
                            //   ),
                            // ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 40.0),
                              child: ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: controller.readypaper.length,
                                itemBuilder: (context, index) {
                                  final thesis = controller.readypaper[index];
                                  return SimilarThesisCard(thesis: thesis);
                                },
                              ),
                            ),
                          ],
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
