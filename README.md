# مصروفي الذكي (Smart Wallet)

تطبيق Flutter لتتبع المصاريف الشخصية، لا يكتفي بتسجيل الأرقام، بل **يحلّلها**: يتوقع مصاريف الشهر القادم، يكشف العمليات غير المعتادة، ويعطي رؤى مكتوبة قابلة للتنفيذ.

## المشكلة
أغلب تطبيقات المصاريف تعرض ما صرفتَه فقط. هذا التطبيق يجيب عن: *"هل أنا ماشي ضمن ميزانيتي؟ وإيش المتوقع الشهر الجاي؟ وهل في صرفة غريبة؟"*

## الميزات
- لوحة تحكم: ملخص الشهر، تقدم الميزانية، الإسقاط حتى نهاية الشهر، أعمدة 6 أشهر، ودونات الفئات.
- **توقع الشهر القادم** بالانحدار الخطي (OLS) مع مؤشر جودة R².
- **كشف الشذوذ** باستخدام Modified Z-score (الوسيط + MAD) لكل فئة.
- رؤى ذكية: تجاوز الميزانية، ارتفاع فئة معينة، الاتجاه العام.
- واجهة عربية RTL كاملة، وضع داكن، Material 3.
- تخزين محلي (يعمل بدون إنترنت)، وبيانات تجريبية بضغطة واحدة.

## التشغيل
```bash
# داخل مجلد المشروع (مرة واحدة لتوليد مجلدات المنصات)
flutter create . --project-name smart_wallet --platforms=android,ios
flutter pub get
flutter test
flutter run
```
بعد التشغيل: القائمة ⋮ ← **بيانات تجريبية** لرؤية الرسوم والتوقعات مباشرة.

## هيكلة المشروع
```
lib/
  models/      Expense + ExpenseCategory
  services/    insights_service.dart (منطق التحليل، بدون UI)  storage_service.dart
  providers/   ExpenseProvider (إدارة الحالة)
  screens/     dashboard / expenses / insights / add_expense_sheet / home_shell
  widgets/     charts (fl_chart) + بطاقات مشتركة
test/          اختبارات وحدة لمنطق التحليل
```
فصل منطق التحليل عن الواجهة هو ما يجعله قابلًا للاختبار والاستبدال لاحقًا







<img width="1080" height="2220" alt="Screenshot_1795866593" src="https://github.com/user-attachments/assets/d9b73c16-25e3-46e8-9ecf-6d72cd9280b2" />

<img width="1080" height="2220" alt="Screenshot_1795866620" src="https://github.com/user-attachments/assets/b5f8da38-de84-4def-9796-434764b8571b" />

<img width="1080" height="2220" alt="Screenshot_1795866643" src="https://github.com/user-attachments/assets/0aebf223-1029-4c3e-ab4a-85b95a708167" />







<img width="1080" height="2220" alt="Screenshot_1795866656" src="https://github.com/user-attachments/assets/0d8834d3-68a5-4c22-9fc7-c332e57c5fb7" />






<img width="1080" height="2220" alt="Screenshot_1795867253" src="https://github.com/user-
  attachments/assets/caaf0ed2-a278-4dc3-bc2f-a4c417ba867e" />





  <img width="1080" height="2220" alt="Screenshot_1795867260" src="https://github.com/user-attachments/assets/20d94c80-cfa5-42a7-92ad-6581748db4f3" />






<img width="1080" height="2220" alt="Screenshot_1795866656" src="https://github.com/user-attachments/assets/1a223f75-be6d-44f1-a247-b4a663aa7aec" />
<img width="1080" height="2220" alt="Screenshot_1795866656" src="https://github.com/user-attachments/assets/cb1b0ee7-2350-43fb-8c4e-8e5dfc2451f8" />



.

## خارطة التطوير
1. استبدال الانحدار الخطي بنموذج TFLite يعمل على الجهاز.
2. مزامنة سحابية (Firebase/Supabase) مع نمط Offline-first.
3. تصدير تقرير شهري PDF/CSV.
4. إشعارات عند اقتراب الميزانية من النفاد.
