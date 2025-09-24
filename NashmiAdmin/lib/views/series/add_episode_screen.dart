import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nashmi_admin_v2/services/supabase_service.dart';
import 'package:uuid/uuid.dart';

class AddEpisodeScreen extends StatefulWidget {
  final String seriesId;
  final String seriesTitle;

  const AddEpisodeScreen({
    super.key,
    required this.seriesId,
    required this.seriesTitle,
  });

  @override
  State<AddEpisodeScreen> createState() => _AddEpisodeScreenState();
}

class _AddEpisodeScreenState extends State<AddEpisodeScreen> {
  final SupabaseService supabaseService = Get.find<SupabaseService>();
  final Uuid uuid = const Uuid();

  final TextEditingController episodeNumberController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController videoUrlController = TextEditingController();

  bool isSaving = false;

  @override
  void dispose() {
    episodeNumberController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    videoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveEpisode() async {
    if (titleController.text.isEmpty ||
        videoUrlController.text.isEmpty ||
        episodeNumberController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى ملء جميع الحقول المطلوبة',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final episodeData = {
        'id': uuid.v4(),
        'series_id': widget.seriesId,
        'episode_number': int.tryParse(episodeNumberController.text) ?? 0,
        'title': titleController.text,
        'description': descriptionController.text,
        'video_url': videoUrlController.text,
        'duration': 0,
        'views': 0,
        'is_active': true,
        'posters': '',
      };

      await supabaseService.addEpisode(episodeData);

      Get.snackbar(
        'نجاح',
        'تم إضافة الحلقة بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.back(result: true); // Return true to indicate success
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في إضافة الحلقة: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إضافة حلقة لـ ${widget.seriesTitle}'),
        actions: [
          if (isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveEpisode,
              child: const Text(
                'حفظ',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: episodeNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'رقم الحلقة *',
                  border: OutlineInputBorder(),
                  hintText: '1',
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الحلقة *',
                  border: OutlineInputBorder(),
                  hintText: 'أدخل عنوان الحلقة',
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'وصف الحلقة',
                  border: OutlineInputBorder(),
                  hintText: 'أدخل وصف الحلقة',
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: videoUrlController,
                decoration: const InputDecoration(
                  labelText: 'رابط الفيديو *',
                  border: OutlineInputBorder(),
                  hintText: 'https://example.com/episode1.m3u8',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : _saveEpisode,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : const Text('إضافة الحلقة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
