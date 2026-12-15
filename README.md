# لقطة Laqta iOS

تطبيق SwiftUI عربي RTL لخصومات الجهات في قطر. البيانات المضمنة `Laqta/Resources/offers.json` مصدّرة من قاعدة مشروع Laqta على Lovable بتاريخ 2026-12-16: 1,451 عرضًا (تستاهل 871 + مزايا 580). كل برنامج خصم جديد في البيانات يظهر كفلتر تلقائيًا.

## التشغيل
افتح `Laqta.xcodeproj` في Xcode، اختر فريق التطوير، وشغّل على محاكي أو جهاز iOS 17+.

## Bundle ID المقترح
`com.fahadanalhajri.laqta` — سجّله في Apple Developer بنفس الصيغة قبل الرفع.

## TestFlight
1. Xcode > Signing & Capabilities: اختر Team حق حساب مطور فهد وتأكد من Bundle ID.
2. Product > Archive (Any iOS Device).
3. Organizer > Distribute App > App Store Connect > Upload.
4. App Store Connect > TestFlight: أضف مختبرين داخليين، وبعد معالجة البناء فعّل الاختبار.
5. قبل App Store: سياسة خصوصية، أيقونة نهائية، لقطات شاشة، ومراجعة دقة العروض وتواريخ انتهائها.

ملاحظة: لا أسرار في المشروع؛ البيانات لقطة مضمنة، وتحديثها لاحقًا يكون بتصدير جديد أو API عام للقراءة فقط.
