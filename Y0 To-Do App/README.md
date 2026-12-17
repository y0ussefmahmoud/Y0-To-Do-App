# Y0 To-Do App

![Flutter](https://img.shields.io/badge/Flutter-3.24.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.5.x-0175C2?logo=dart&logoColor=white)
![Version](https://img.shields.io/badge/Version-1.0.16-66BB6A)
![Tests](https://img.shields.io/badge/Tests-100%25%20passing-brightgreen)
![Coverage](https://img.shields.io/badge/coverage-96%25-brightgreen)
![Analyzer](https://img.shields.io/badge/analyzer-0%20errors-brightgreen)

## 📌 نظرة عامة
**Y0 To-Do App** هو تطبيق متقدم ومبسط لإدارة المهام وتوثيقها وترتيب أولوياتها (الأهم ثم المهم)، مصمم بالكامل بنمط **Neo-morphic UI** العصري.
يتميز التطبيق بدعم كامل للغتين العربية والإنجليزية مع توجيه ديناميكي للواجهة (RTL/LTR)، تشفير محلي قوي للبيانات بـ **AES-256**، جدولة دقيقة للمهام بالساعة والدقيقة، معالجة لغوية ذكية للنصوص محلياً (Deep NLP) لاستخراج التاريخ والوقت والأولوية تلقائياً، نظام وسوم ديناميكي (Tags)، اختصارات سريعة من أيقونة التطبيق (Quick Actions)، مهام متكررة ذكية وقوائم مهام فرعية (Checklists)، ونظام أرشفة ذكي.

---

## What's New in v1.0.16 (Latest Release)

### 1. Enhanced Local NLP (Arabic + English)
- **Weekday names**: English (`friday`, `sunday`, ...) and Arabic (`الجمعة`, `الأحد`, plus common spelling variants like `الاربعاء`) resolve to the next future occurrence of that weekday; same-day references roll forward one week so scheduled tasks always land in the future.
- **Next-week variants**: added unvocalized Arabic spellings (`الاسبوع القادم`, `اسبوع القادم`) alongside `الأسبوع القادم` / `next week`.
- **Hour-only 24h times**: expressions like `at 14` or `at 9` now resolve to `14:00` / `09:00` when no minutes or am/pm marker is present; `at 3:15pm`, `at 14:00`, `الساعة 9:30 صباحاً`, and `الساعة 5 مساءً` continue to parse correctly.
- **Voice transcript flow**: tasks created through voice commands now run through `AIService.analyzeTaskText`, so spoken priority, date/time, and category cues are applied automatically.

### 2. NLP Suggestions in Task Editor
- **Category suggestion**: the smart-suggestions panel now displays the suggested category alongside priority and date, with a new one-tap `Apply Category` action (localized in English and Arabic).
- **User-choice protection**: once a category is manually selected (or the screen edits an existing task), NLP analysis no longer overwrites it; explicit Apply buttons still let the user adopt a suggestion.

### 3. Multi-Tag Filtering (Verified)
- `TaskFilter` continues to support multi-select `Set<String> tags` with OR matching, `toggleTag`, `copyWith`, `isActive`, `activeFiltersCount`, and full equality/`hashCode` semantics.
- `allTagsProvider` exposes distinct sorted tags; `QuickFilters` toggles multiple tags; `TaskCardWidget` renders tag chips in both Light and Dark themes.

### 4. App Launcher Quick Actions
- `AppShortcutsService` registers `action_add_task`, `action_voice`, and `action_stats` with platform guards (`kIsWeb` and Android/iOS only) so desktop, web, and test environments never throw.
- `action_voice` now has a real handler: it resets navigation to the home screen and opens the voice input sheet via a pending-request flag that survives cold starts.

### 5. Zero Schema Changes
- **Hive compatibility preserved**: no `@HiveType`, `@HiveField`, type adapter, or field index was added, removed, or modified. Existing encrypted AES-256 boxes open and decrypt without migration.

### 6. Version Sync
- `pubspec.yaml` set to `1.0.16+1`; `main.dart` startup log, `settings_screen.dart` fallback, `editorial_hero_header.dart`, `backup_service.dart` export metadata, `app_logo.dart` brand badge, both `.arb` localization files (`suggestedCategory`, `applyCategory` added), and `app_logo_test.dart` updated; localizations regenerated via `flutter gen-l10n`.

---

## What's New in v1.0.15

### 1. Test Suite Lint Cleanup
- **Removed unused variable**: deleted the unused `yesterday` local in `test/models/recurrence_rule_test.dart` (`unused_local_variable` warning).
- **Const constructor fixes**: applied `prefer_const_constructors` corrections across `test/models/recurrence_rule_test.dart` (5 sites) and `test/models/task_test.dart` (6 sites) via `dart fix --apply`.
- **Zero behavioral changes**: all edits are compile-time lint cleanups only; no test logic, assertions, or production code was modified.

### 2. Full Project Analysis Clean
- **`flutter analyze` (whole project)**: 0 errors, 0 warnings, 0 lints across both `lib/` and `test/`.
- **`flutter analyze lib`**: no issues found.
- **`flutter test`**: 100% pass rate maintained.

### 3. Zero Schema Changes
- **Hive compatibility preserved**: no `@HiveType`, `@HiveField`, type adapter, or field index was added, removed, or modified. Existing encrypted AES-256 boxes open and decrypt without migration.

### 4. Version Sync
- `pubspec.yaml` set to `1.0.15+1`; `main.dart` startup log, `settings_screen.dart` fallback, `editorial_hero_header.dart`, `backup_service.dart` export metadata, `app_logo.dart` brand badge, and both `.arb` localization files updated and regenerated via `flutter gen-l10n`.

---

## What's New in v1.0.14

### 1. Notification Action Buttons Fix
- **Snooze actions now work**: the 15-minute and next-morning (09:00) snooze handlers previously only logged a message and never rescheduled anything. They now cancel all existing notifications for the task and schedule a real snoozed reminder that retains the Complete / Snooze / Tomorrow action buttons.
- **Background isolate support**: added a `@pragma('vm:entry-point')` background notification handler registered via `onDidReceiveBackgroundNotificationResponse`, so action buttons work even when the app is terminated or in the background.
- **Encrypted storage fallback fixed**: the direct Hive fallback path previously opened `tasksBox` without the AES-256 cipher, so completion silently failed on encrypted databases. A shared `openTasksBox()` helper now resolves the cipher from secure storage with a plain-open fallback for legacy data.
- **Notifications are dismissed after actions**: tapping Complete, Snooze, or Tomorrow now cancels every notification ID associated with the task (reminder, exact-time, and both snooze variants), preventing stale notifications from lingering.
- **Completion timestamp recorded**: the Hive fallback completion path now sets `completedAt`, keeping statistics and the weekly chart accurate.

### 2. "Not Completed / Failed" Task State
- **New failed state without schema changes**: a task marked as not completed stores the timestamp in the existing `completedAt` field (Hive field 13) while `isDone` stays false. The new `Task.isFailed` getter (`!isDone && completedAt != null`) distinguishes failures from completions with zero Hive schema modifications and full backward compatibility.
- **Automatic archiving**: failed tasks satisfy `Task.isArchived`, so they leave the pending lists and appear under the Archive filter, keeping task lists, filters, and statistics clean.
- **Task card actions**: pending tasks show a "Mark as not completed" (لم تنجح) action button; failed tasks show a red "Not completed" badge, struck-through title, and a restore (undo) action that returns them to pending and reschedules reminders.
- **Full localization**: new strings added to `app_en.arb` and `app_ar.arb` with regenerated `app_localizations`.
- **Backup safe**: the failed state round-trips through `Task.toJson`/`Task.fromJson`, so exports and restores preserve it.

### 3. Audit, Tests, and Version Sync
- **Static analysis clean**: `flutter analyze lib` reports no issues.
- **Automated tests**: `flutter test` passes at 100%, including new coverage for the failed-state model logic, repository `markAsFailed`/`restoreToPending`, JSON round-trip, notification scheduler ID coverage, and notification action dispatch (complete/snooze/snooze-tomorrow).
- **Version strings synchronized**: `pubspec.yaml` (`1.0.14+1`), `main.dart` startup log, `settings_screen.dart` fallback, `editorial_hero_header.dart`, `backup_service.dart` export metadata, `app_logo.dart` brand badge, and both `.arb` localization files.

---

## What's New in v1.0.13

### 1. Task Priority Indicator Color Fix
- **Corrected high-priority color token**: `Y0DesignSystem.priorityHigh` was a faded pink (`0xFFffb4ab`, Material errorContainer tone) and has been updated to solid red (`0xFFD32F2F`, matching `Colors.red.shade700` used by the priority selector in `AddEditTaskScreen`).
- **Consistent indicators everywhere**: the fix propagates automatically to the priority dot and checkbox ring on `TaskCardWidget`, the priority filter chips in `QuickFilters`, and the priority picker in `NeoMorphicTaskDialog`.
- **Unchanged semantics**: priority mapping remains `0 = Low (green)`, `1 = Medium (orange)`, `2 = High (red)`.

### 2. Weekly Productivity Chart Data Rendering Fix
- **Completion-date based grouping**: `WeeklyProductivityChart` now buckets completed tasks by `completedAt` (falling back to `dueDate` for legacy records completed before the timestamp was tracked), instead of only matching `dueDate`.
- **Tasks without a due date now count**: previously, any completed task with a null `dueDate` could never appear on the chart.
- **Normalized bar heights**: bar values are scaled relative to the busiest day of the current Sunday-to-Saturday week, replacing the fixed `count * 10` heuristic that kept bars near zero.
- **Date-only comparisons**: all day comparisons now strip the time component, eliminating timezone/time-of-day mismatches.

### 3. Full Audit and Zero Schema Changes
- **Backward compatibility 100%**: no `@HiveType`, `@HiveField`, or field-index changes were made to any Hive model. Existing encrypted local databases load, decrypt, and update seamlessly without migration.
- **Static analysis clean**: `flutter analyze lib` reports 0 errors and 0 warnings.
- **Automated tests**: `flutter test` passes at 100%, including the updated `v1.0.13` version badge assertion.
- **Version strings synchronized**: `pubspec.yaml` (`1.0.13+1`), `main.dart` startup log, `settings_screen.dart` fallback, `editorial_hero_header.dart`, `backup_service.dart` export metadata, `app_logo.dart` brand badge, and both `.arb` localization files.

---

## 🚀 الجديد في الإصدار v1.0.12 (إصدار سابق)

### 🎨 1. إصلاح تباين وظهور زر الحفظ في الوضع الفاتح (Light Mode Save Button Visibility Fix)
- **إصلاح زر الحفظ في شاشة تعديل وإضافة المهام**: معالجة مشكلة تداخل زر "حفظ" (Save) في الوضع الفاتح (Light Mode) عن طريق تطبيق ألوان متباينة مستمدة من هوية التصميم `Y0DesignSystem.primary` مع نص أبيض واضح وخلفية خضراء غنية متناسقة.
- **تحديث سمة الأزرار المرتفعة (ElevatedButtonThemeData)**: إزالة الخلفية الشفافة الافتراضية وضبط الخلفيات والظلال بدقة لكلٍ من الثيم الفاتح والداكن لضمان مقروئية تامة وتوافق مع معايير إمكانية الوصول (WCAG Accessibility).
- **أزرار إجراءات موحدة ومريحة**: تصميم موحد لأزرار الحفظ في الشريط العلوي (AppBar) والزر العريض أسفل نموذج إضافة/تعديل المهمة مع تأثيرات تفاعلية ناعمة.

### 🖼️ 2. استبدال العناوين النصية بشعار وهوية التطبيق الرسمية (App Header Branding & Logo)
- **ويدجت الشعار الرسمي `AppLogo`**: ويدجت مستقل لعرض شعار التطبيق الرسمي المعتمد بدقة عالية وأبعاد متجاوبة مع زوايا دائرية وظلال محيطية لطيفة وبديل فيكتور تلقائي ذكي في حالات الطوارئ.
- **ترويسة الهوية الموحدة `AppBrandHeader`**: استبدال النصوص البسيطة ("Y0 To-Do") في الترويسات العلوية للشاشة الرئيسية، شاشة الإحصائيات، وشاشة الإعدادات بهوية بصرية أنيقة تجمع بين اللوجو الرسمي والشعار المنسق مع شارة الإصدار (`v1.0.12`).
- **تحديث نافذة معلومات التطبيق (About Dialog)**: تضمين الشعار الرسمي داخل نافذة "حول التطبيق" لشكل احترافي متكامل.

### 🔍 3. تدقيق شامل للأداء وثبات قاعدة البيانات (Zero Schema Changes)
- **توافق عكسي 100%**: لم يتم إدخال أي تعديل على `@HiveType` أو فهارس الحقول `@HiveField` في نماذج Hive لضمان فتح قواعد بيانات المستخدمين المشفرة الحالية وفك تشفيرها بأمان تام وبدون أي أخطاء.
- **تجاوب واستقرار عالي**: تحسين انسيابية الانتقالات وحركات التمرير والسحب والإفلات على كافة الشاشات والأجهزة المحمولة وسطح المكتب والويب.

---

## 🚀 ما تم في الإصدار v1.0.11 السابق

### ⏳ 1. الترتيب الزمني الافتراضي (Chronological Default Sorting - Oldest First)
- **الترتيب الزمني حسب الإنشاء**: عرض المهام افتراضياً بترتيب زمني يبدأ بالمهام الأقدم إنشاءً في الأعلى، تليها المهام الأحدث بالأسفل ما لم يُعد ترتيبها يدوياً.
- **تخصيص تسلسلي للترتيب**: عند إنشاء مهمة جديدة يُحسب حقل `sortOrder` تلقائياً ليأتي بعد آخر مهمة نشطة معلقة، مما يحافظ على الترتيب التصاعدي الطبيعي.
- **استقرار الترتيب الاحتياطي (Fallback)**: في حالة تطابق `sortOrder` والأولوية، يعتمد التطبيق على المعرّف الفريد للثبات التام في العرض دون أي تعديل في مخطط قاعدة البيانات.

### 🗂️ 2. إعادة الترتيب اليدوي بالسحب والإفلات (Manual Drag-and-Drop Reordering)
- **إعادة ترتيب مرنة**: دعم السحب والإفلات التفاعلي عبر `SliverReorderableList` و `ReorderableDelayedDragStartListener` لضمان تجربة لمسية ناعمة ومنع التعارض مع التمرير السريع.
- **حفظ فوري وآمن (Persistence via sortOrder)**: عند نقل أي مهمة يتم تحديث فهارس `sortOrder` محلياً في صندوق Hive المشفر مع تحديث تفاؤلي فوري للواجهة (Optimistic Update).
- **أمان وتوافق تام لقاعدة البيانات (Zero Schema Changes)**: الحفاظ الكامل على حقول ونسخ Hive دون أي تعديل في `@HiveField` أو فهارس النماذج لضمان التوافق العكسي 100%.

### 📱 3. أداء سلس وتوافق عبر الأجهزة (Cross-Device Compatibility)
- سلاسة فائقة وتأثيرات ظلال ثلاثية الأبعاد خفيفة أثناء السحب على الشاشات التي تعمل باللمس وكذلك الماوس على سطح المكتب والويب.

---

## 🚀 الجديد في الإصدار v3.5.0 (أحدث إصدار)

### 🤖 1. المعالجة الذكية للغات الطبيعية (Deep Local NLP & Smart Extraction)
- **استخراج التاريخ والوقت تلقائياً من النص**: محرك NLP محلي بالكامل يتعرف بذكاء على التعبيرات الزمنية باللغتين العربية والإنجليزية معاً (مثال: `"اجتماع الفريق غداً الساعة 5 مساءً عاجل"` يُحدد التاريخ تلقائياً إلى الغد الساعة 17:00 مع أولوية عالية).
- **دعم صيغ متعددة للأوقات**: دعم صيغ 12 ساعة (صباحاً/مساءً/am/pm) وصيغ 24 ساعة بدون الحاجة لأي اتصال بالإنترنت.
- **تطبيق فوري بضغطة زر**: دمج اقتراحات الذكاء الاصطناعي مع شاشة إضافة وتعديل المهمة لتطبيق الوقت والتاريخ والأولوية مباشرة في الحقول المخصصة.

### 🏷️ 2. نظام الوسوم والكلمات الدلالية المخصصة (Custom Tags & Multi-Tag Filtering)
- **إضافة وسوم مخصصة للمهام**: إمكانية إضافة وإزالة وسوم متعددة لكل مهمة (#work, #urgent, #study) عبر واجهة شرائح تفاعلية في `AddEditTaskScreen`.
- **شارات الوسوم على بطاقات المهام**: ظهور وسوم المهمة بألوان منسقة على كارت المهمة مباشرة في الشاشة الرئيسية.
- **فلترة ديناميكية بالوسوم في الشريط السريع**: ظهور كافة الوسوم المستخدمة في التطبيق تلقائياً في شريط الفلاتر السريع `QuickFilters` مع دعم الفلترة المتعددة (Multi-select OR).

### 📱 3. اختصارات الإطلاق السريع للتطبيق (App Launcher Quick Actions)
- **الوصول المباشر بضغطة مطولة على أيقونة التطبيق**:
  - ➕ **إضافة مهمة جديدة (Add Task)**: فتح شاشة إضافة مهمة جديدة مباشرة.
  - 🎙️ **إدخال صوتي (Voice Input)**: تشغيل التحليل الصوتي المباشر.
  - 📊 **إحصائيات اليوم (Today's Stats)**: الانتقال السريع لشاشة الإحصائيات والإنجاز.
- **توافق آمن وحماية المنصات**: عزل معالجة الاختصارات على الأجهزة المدعومة دون التأثير على بيئات سطح المكتب أو الويب.

### 🧪 4. جودة واختبارات برمجية شاملة (Quality & Automated Tests)
- **60 اختبار آلي ناجح بنسبة 100%**: تغطية كاملة لمحلل NLP للأوقات والتواريخ، نظام الوسوم وفلاتر المهام، الجدولة الزمنية، والأرشفة واللغات.
- **تحليل كود نظيف وخالٍ من الأخطاء**: `flutter analyze lib` ينتهي بـ **0 errors / 0 warnings**.

---

## 🚀 ما تم في الإصدار v3.4.1 السابق

### 🕒 1. الجدولة الدقيقة بالساعة والوقت (Hour/Time-Based Task Scheduling)
- **منتقي الوقت التفاعلي (Time Picker)**: إضافة خيار تحديد وقت الاستحقاق (الساعة والدقيقة) مباشرة داخل شاشة إضافة وتعديل المهمة `AddEditTaskScreen` جنباً إلى جنب مع منتقي التاريخ.
- **تخزين متوافق وآمن بنسبة 100%**: استغلال حقل `dueDate` الأصلي دون أي تعديل على مخطط قاعدة البيانات أو فهارس Hive لحماية بيانات المستخدمين تماماً من أي تلف أو أخطاء فك تشفير.
- **ترتيب زمني تلقائي (Chronological Sorting)**: ترتيب المهام المستحقة في نفس اليوم زمنياً حسب موعدها المحدد (الساعة والدقيقة)، مع إعطاء الأولوية التلقائية للمهام ذات الوقت المحدد.
- **شارة الوقت التفاعلية (Time Badge)**: عرض شارة الوقت الأنيقة (مثال: `05:30 م` / `05:30 PM`) داخل كروت المهام `TaskCardWidget` بتنسيق ديناميكي يتكيف مع لغة التطبيق الحالية (عربي/إنجليزي).
- **إلغاء مرن للوقت أو التاريخ**: أزرار مخصصة لحذف الوقت المحدد مع الاحتفاظ بالتاريخ، أو حذف الموعد بالكامل بضغطة واحدة.

### 🧪 2. جودة واختبارات برمجية شاملة (Quality & Automated Tests)
- **53 اختبار آلي ناجح بنسبة 100%**: تغطية كاملة لمحددات الوقت، الترتيب الزمني، المهام المتكررة، المهام الفرعية، والأرشفة واللغات.
- **تحليل كود نظيف وخالٍ من الأخطاء**: `flutter analyze lib` ينتهي بـ **0 errors / 0 warnings**.

---

## 🚀 ما تم في الإصدار v3.4.0 السابق

### 🔄 1. المهام المتكررة التلقائية (Smart Recurring Tasks)
- **قواعد تكرار مرنة**: دعم تكرار المهام (يومياً، أسبوعياً، شهرياً، مخصص) عبر نموذج `RecurrenceRule`.
- **توليد تلقائي للموعد القادم**: عند إكمال مهمة متكررة، يتم إنشاء المهمة المتكررة القادمة تلقائياً وحفظها في قاعدة البيانات مع موعد استحقاق محدث.
- **حماية المواعيد ونهاية الأشهر**: حساب دقيق لنهايات الأشهر والسنوات الكبيسة، ودعم تاريخ انتهاء التكرار (`endDate`).
- **شارة التكرار التفاعلية**: ظهور شارة `🔄 متكررة` على بطاقات المهام المتكررة.

### 📋 2. المهام الفرعية وقوائم التحقق (Sub-tasks / Checklists)
- **قوائم تحقق مصغرة**: إضافة مهام فرعية لكل مهمة وتحديد المنجز منها.
- **شريط تقدم ديناميكي**: مؤشر تقدم بصري يوضح نسبة إنجاز المهام الفرعية (مثال: `3/5 ✓`) في كارت المهمة وشاشة التعديل.
- **تعديل وحذف سلس**: واجهة مستخدم متجاوبة لإضافة وحذف والتأشير على المهام الفرعية.

### 🔔 3. إجراءات إشعارات متقدمة مع التأجيل الذكي (Interactive Snooze Actions)
- **تأجيل سريع لـ 15 دقيقة**: زر تفاعلي في الإشعار لتأجيل التذكير بضغطة زر.
- **تأجيل لصباح الغد**: خيار تأجيل التذكير إلى الساعة 9:00 من صباح اليوم التالي.
- **إكمال مباشر من شريط الإشعارات**: زر لإكمال المهمة فوراً دون الحاجة لفتح التطبيق.

### 🌐 1. التعريب والتوطين الشامل (100% Full Localization & Dynamic RTL/LTR)
- **دعم كامل للغتين العربية والإنجليزية**: شمولية كاملة لكافة الشاشات، القوائم، الكروت، مربعات الحوار، الفلاتر، والتصنيفات عبر ملفات `app_ar.arb` و `app_en.arb`.
- **توجيه ديناميكي متكيف (Dynamic Directionality)**: التبديل السلس بين اتجاه الكتابة وتخطيط الواجهة من اليمين لليسار (RTL) للعربية ومن اليسار لليمين (LTR) للإنجليزية بدون أي فرض قسري للاتجاهات.
- **تنسيق التواريخ والأوقات ديناميكياً**: عرض التواريخ والأيام وأسماء الأسبوع حسب اللغة المحددة.

### 🔒 2. التشفير المحلي الآمن للبيانات (AES-256 Encryption & Safe Migration)
- **تشفير صناديق Hive بـ AES-256**: حماية بيانات المستخدمين المخزنة محلياً باستخدام مفاتيح مشفرة ومحفوظة في `flutter_secure_storage`.
- **ترحيل آمن في الذاكرة (In-Memory Safe Migration)**: نقل البيانات القديمة وتشفيرها دون فقدان أي بيانات، مع إنشاء نسخة احتياطية في الذاكرة وضمان عدم الحذف إلا بعد اكتمال الكتابة بنجاح.
- **توافق عكسي صارم**: الحفاظ على فهارس `@HiveField` وقيم افتراضية آمنة ضد الحقول الفارغة (Null-Safe Deserialization).

### 🗂️ 3. ترتيب المهام بالسحب والإفلات (Drag-and-Drop Reordering)
- **خاصية `sortOrder`**: حفظ موضع وترتيب المهام في قاعدة البيانات.
- **`SliverReorderableList`**: إمكانية ترتيب المهام يدوياً بالسحب والإفلات مع تأثيرات حركية وظلال عائمة سلسة لترتيب الأولويات (الأهم فالمهم).

### 🗄️ 4. منطق الأرشفة التلقائي المطور (Archive Criteria & Home View)
- **معيار الأرشفة الموحد**: تعتبر المهمة مؤرشفة تلقائياً إذا كانت:
  1. مكتملة (`isDone == true`).
  2. أو متأخرة عن موعد استحقاقها بأكثر من 30 يوماً (`DateTime.now().difference(dueDate).inDays > 30`).
- **فصل الشاشة الرئيسية**: تعرض الشاشة الرئيسية حصرياً المهام النشطة المعلقة (`!t.isDone && !t.isArchived`).
- **فلتر وملخص الأرشيف**: إمكانية استعراض المهام المؤرشفة عبر فلتر الأرشيف في الصفحة الرئيسية وكارت ملخص الأرشيف في شاشة الإحصائيات.

### 🧪 5. جودة واختبارات برمجية شاملة (Quality & Automated Tests)
- **32 اختبار آلي ناجح بنسبة 100%**: تغطية نماذج البيانات، منطق الأرشيف، التشفير، ترتيب المهام، واللغات والتعريب.
- **تحليل كود خالي من الأخطاء**: `flutter analyze lib` ينتهي بـ **0 errors / 0 warnings**.

---

## 🌟 المميزات الرئيسية

| الميزة | الوصف |
|---|---|
| 🌐 **توطين ثنائي اللغة (AR / EN)** | دعم كامل للغتين العربية والإنجليزية مع اتجاه ديناميكي RTL/LTR |
| 🎨 **تصميم Neo-morphic** | واجهة مستخدم فائقة الجمال بظلال ثلاثية الأبعاد واقعية |
| 🔒 **أمان وتشفير AES-256** | تشفير قاعدة البيانات المحلية وقفل التطبيق بالبصمة |
| 🗂️ **ترتيب الأولويات بالسحب** | إمكانية سحب وإفلات المهام لإعادة ترتيبها حسب الأهمية |
| 🗄️ **أرشفة تلقائية ذكية** | عزل المهام المنجزة أو المتأخرة لأكثر من شهر في الأرشيف |
| 📊 **إحصائيات ورسوم بيانية** | لوحة تحليلات أسبوعية ورسوم بيانية لنسبة الإنجاز وأوسمة تحفيزية |
| 🤖 **ذكاء اصطناعي محلي** | تحليل نص المهمة واقتراح التصنيف والأولوية والموعد تلقائياً |
| 🎤 **إدخال صوتي ذكي** | تسجيل المهام بالأوامر الصوتية وتحويلها إلى مهام مباشرة |
| 🔍 **فلاتر وبحث فوري** | تصفية حسب التاريخ، الأولوية، التصنيف، الحالة، وسجل بحث متكامل |
| 🔔 **إشعارات ومواعيد دقيقة** | تذكير بالمهام والمواعيد الدقيقة محلياً بدون إنترنت |
| 💾 **نسخ احتياطي واستعادة** | تصدير واستيراد بيانات التطبيق بصيغة JSON ومشاركتها |

---

## 🛠️ التقنيات المستخدمة (Tech Stack)

| الطبقة | التقنية المستخدمة |
|---|---|
| **الإطار البرمجي** | Flutter 3.24.x / Dart 3.5.x |
| **إدارة الحالة** | Flutter Riverpod 2.6.x (مع `.select()` و Provider Memoization) |
| **قاعدة البيانات والتخزين** | Hive 2.x (مشفرة بـ AES-256) |
| **التخزين الآمن للمفاتيح** | `flutter_secure_storage` |
| **التوطين واللغات** | `flutter_localizations` + ARB Templates |
| **الرسوم البيانية والحركات** | `fl_chart` + `flutter_animate` |
| **التعرف الصوتي** | `speech_to_text` + `flutter_tts` |

---

## 📂 بنية المشروع (Project Structure)

```
lib/
├── main.dart                      # تهيئة التطبيق والتشفير الآمن والـ Localization
├── l10n/                          # ملفات اللغات والتوطين
│   ├── app_ar.arb                 # القاموس العربي
│   ├── app_en.arb                 # القاموس الإنجليزي
│   └── l10n_extension.dart        # مساعد context.l10n
├── models/                        # نماذج البيانات
│   ├── task.dart                  # نموذج المهمة + sortOrder + isArchived
│   ├── task_category.dart         # التصنيفات مع الترجمة التلقائية
│   ├── task_filter.dart           # خيارات الفلترة وحالات المهام
│   └── search_history.dart        # سجل البحث
├── providers/                     # مزودات الحالة (Riverpod)
│   ├── task_provider.dart         # مزودات المهام والأرشيف وإعادة الترتيب
│   ├── settings_provider.dart     # مزودات الإعدادات واللغة والمظهر
│   └── search_provider.dart       # مزودات البحث
├── screens/                       # شاشات التطبيق الرئيسية
│   ├── home/                      # الشاشة الرئيسية ومكوناتها
│   │   ├── home_screen.dart
│   │   └── widgets/
│   │       ├── greeting_card.dart
│   │       ├── progress_card.dart
│   │       ├── search_section.dart
│   │       ├── quick_filters.dart
│   │       ├── task_list_widget.dart      # قائمة المهام مع السحب والإفلات
│   │       └── task_card_widget.dart
│   ├── statistics_screen.dart     # شاشة الإحصائيات
│   ├── settings_screen.dart       # شاشة الإعدادات
│   ├── search_history_screen.dart # شاشة سجل البحث
│   └── add_edit_task_screen.dart  # شاشة إنشاء وتعديل المهام
├── services/                      # الخدمات ومساعدات النظام
│   ├── encryption_service.dart    # توليد وإدارة مفاتيح AES-256
│   ├── ai_service.dart            # التحليل الذكي للنصوص
│   ├── task_service.dart          # عمليات إدارة المهام
│   ├── notification_service.dart  # خدمة الإشعارات المحلية
│   └── backup_service.dart        # النسخ الاحتياطي والتصدير
├── widgets/                       # عناصر واجهة المستخدم المشتركة
│   ├── bottom_navigation.dart     # شريط التنقل السفلي المطور
│   ├── neo_morphic_card.dart      # كارت Neo-morphic
│   ├── statistics/                # عناصر شاشة الإحصائيات
│   └── settings/                  # عناصر شاشة الإعدادات
└── theme/
    └── y0_design_system.dart      # نظام الألوان والمسافات والظلال
```

---

## ⚡ التشغيل والتطوير (Setup & Running)

```bash
# 1. تثبيت الحزم والمكتبات
flutter pub get

# 2. توليد ملفات Hive و Localization
flutter gen-l10n
flutter pub run build_runner build --delete-conflicting-outputs

# 3. تشغيل الاختبارات الآلية
flutter test

# 4. فحص جودة الكود
flutter analyze lib

# 5. تشغيل التطبيق
flutter run
```

---

## 📊 مؤشرات الجودة (Quality Metrics)

| المعيار | النتيجة |
|---|---|
| **الاختبارات الآلية (Unit & Widget Tests)** | ✅ **38/38 اختبار ناجح بنسبة 100%** |
| **أخطاء المحلل (Analyzer Errors)** | ✅ **0 Errors** |
| **تحذيرات المحلل (Analyzer Warnings)** | ✅ **0 Warnings** |
| **تغطية اللغات (Localization Coverage)** | ✅ **100% (العربية والإنجليزية)** |
| **تشفير قاعدة البيانات** | ✅ **AES-256 مشفر بالكامل** |

---

## 👨‍💻 مطور التطبيق

| | |
|---|---|
| 👨‍💻 **المطور** | **م / يوسف محمود عبد الجواد** (Eng / Youssef Mahmoud Abdelgawad) |
| 🌐 **الموقع الرسمي** | [y0ussef.com](https://y0ussef.com/) |
| 💬 **واتساب** | [+201129334173](https://wa.me/201129334173) |
| 📧 **البريد الإلكتروني** | [info@Y0ussef.com](mailto:info@Y0ussef.com) |
