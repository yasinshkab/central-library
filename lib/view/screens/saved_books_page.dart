import 'package:bookss/view/widgets/saved_card.dart';
import 'package:flutter/material.dart';
import 'package:bookss/core/theme/app_theme.dart';

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../controllers/thesis_controller.dart';

class SavedBooksPage extends StatelessWidget {
  const SavedBooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThesisController controller = Get.find<ThesisController>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          Obx(
            () =>
                controller.savedTheses.isEmpty
                    ? Center(
                      child: Text(
                        'لا يوجد رسائل محفوظة',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightGray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 130, 8, 100),
                      itemCount: controller.savedTheses.length,
                      itemBuilder: (context, index) {
                        final thesis = controller.savedTheses[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: SavedCard(
                            openPdf: () => controller.openPdf(context, thesis),
                            thesis: thesis,
                            isSaved: true,
                            onSave: () => controller.removeThesis(thesis),
                          ),
                        );
                      },
                    ),
          ),

          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: 130,
              color: AppColors.primary,
              child: SvgPicture.asset(
                'assets/Sprinkle (1).svg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 60, bottom: 20),
                child: Center(
                  child: Text(
                    'الرسائل المحفوظة',
                    style: TextStyle(
                      //fontFamily: 'Cairo',
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
