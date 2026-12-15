# گزارش پیاده‌سازی — مرحله ۱.۵ هفت‌کوچه

وضعیت: **Godot Import، تست خودکار پایان کامل مرحله و خروجی Debug APK موفق؛ تست دستگاه فیزیکی Pending است.**
شاخه: `phase-1.5-art-direction-gameplay`
مبنای شاخه: نسخه canonical مرحله ۱.۳ از `main`
مرجع طراحی: [سند Art Direction و Vertical Slice](PHASE_1_5_ART_DIRECTION_GAMEPLAY_BRIEF.md)

## ۱. دامنه‌ای که اکنون در سورس وجود دارد

- منوی شروع جدید با هویت بصری بازار هزاررنگ و متن فارسی.
- پس‌زمینه SVG با معماری، کاشی‌کاری، طاق‌ها، غرفه‌ها، قالی‌های آویخته، فانوس و کف بازار.
- انیمیشن فریم‌به‌فریم شخصیت با چهار فریم دویدن، pose پرش و pose فرود؛ بازخورد squash/stretch فقط روی لایه بصری و بدون تغییر collider.
- فایل atlas شفاف WebP با شش فریم هم‌اندازه، به‌همراه نسخه‌های SVG قطعات شخصیت برای مرجع طراحی.
- صحنه واقعی بازار با چهار قطعه زمین، سه شکاف تصویری و فیزیکی، دو مانع صندوقی، دو خطر تیغه‌ای، هشت سکه اختیاری و دروازه پایان.
- HUD فارسی برای سکه و امتیاز، مکث، تلاش مجدد، شکست و پایان مرحله.
- اتصال صحنه Vertical Slice به PlayerController و LevelController موجود؛ کد فیزیک/برخورد canonical بازنویسی نشده است.
- گردش ساخت CI به‌روزرسانی شده تا APK گیم‌پلی از صحنه بازار ساخته شود؛ APK عنوان همچنان از منوی اصلی ساخته می‌شود.

## ۲. فایل‌های اصلی افزوده‌شده

- `assets/environments/bazaar_panorama.svg`
- `assets/environments/finish_gate.svg`
- `assets/characters/hero_torso.svg`
- `assets/characters/hero_leg.svg`
- `assets/characters/hero_arm.svg`
- `assets/characters/hero_scarf.svg`
- `assets/characters/hero_atlas.webp`
- `assets/collectibles/coin.svg`
- `assets/obstacles/crate.svg`
- `assets/obstacles/spike_hazard.svg`
- `scenes/gameplay/bazaar_world.tscn`
- `scenes/gameplay/bazaar_vertical_slice.tscn`
- `scripts/player/player_visual.gd`
- `scripts/collectibles/coin.gd`
- `scripts/gameplay/bazaar_vertical_slice.gd`

## ۳. قراردادهای حفظ‌شده

- Godot 4.7.2 Standard و Compatibility renderer.
- 1280×720، افقی، فیزیک 60 Hz.
- سرعت دویدن، گرانش، سرعت پرش، Coyote Time و Jump Buffer مطابق سند حرکت.
- collider بازیکن همچنان 32×48 است؛ rig هنری collider را تغییر نمی‌دهد.
- کنترل اصلی فقط auto-run و پرش یک‌لمسی/Space است.
- هیچ Double Jump، Slide، Combat، Boss Fight، Shield یا افزایش سرعت پنهان وارد نشده است.
- Hazard، شکست، Restart و attempt lifecycle همچنان در LevelController canonical قرار دارند.

## ۴. بررسی‌هایی که انجام شده‌اند

- درخت canonical مخزن و اسناد طراحی بررسی شد.
- شاخه مستقل مرحله ۱.۵ ایجاد شد.
- فایل‌های Asset، Scene، Script و Validator در همان شاخه commit شدند.
- مسیرهای Resource در Sceneها و inventory مورد انتظار به Validator اضافه شدند.
- workflow اندروید طوری تغییر کرد که صحنه `bazaar_vertical_slice.tscn` را به‌عنوان APK گیم‌پلی انتخاب کند.

## ۵. مواردی که هنوز PASS اعلام نمی‌شوند

| Gate | وضعیت |
|---|---|
| بررسی ایستای سورس | PASS — CI |
| Import و Parse واقعی Godot 4.7.2 | PASS — CI |
| اجرای headless و پایان کامل مرحله | PASS — full-stage integration test؛ graphical visual QA همچنان Pending |
| بازبینی واقعی ترکیب و خوانایی تصویر | Pending |
| عبور خودکار از همه موانع اجباری و دروازه پایان | PASS — full-stage integration test؛ بازبینی بصری/دستی Pending |
| Export دو Debug APK و بررسی خروجی | PASS — CI |
| نصب و تست روی Samsung A16 | Pending |
| اندازه‌گیری FPS، memory و input latency روی دستگاه | Pending |

## ۶. شواهد Build تأییدشده

- CI run: `49627759397` — موفق.
- Build source commit: `cdeeb729f3bef3ea3c8b32d92a34edcd102a3c11`.
- Godot: `4.7.2.stable.official.ed1daf0bf`؛ JDK 17؛ Android platform 35؛ ABI `arm64-v8a`.
- `minSdk=24` و `targetSdk=36`؛ فقط Debug signing، بدون کلید انتشار Release.
- Gameplay APK: `HAFT_KOOCHEH_gameplay_prototype_debug.apk`، حجم 28,573,155 bytes، SHA-256: `4c373e8333b4cf09c55d0d8c684b0dadd51b798ec3a9630758f2099aeb219525`.
- Title APK: `HAFT_KOOCHEH_title_debug.apk`، حجم 28,573,155 bytes، SHA-256: `4d8cc403c5d013cca632de0ff81b1b6bda451e267b25d9a5d70256d8553f304f`.
- Full-stage automated playthrough: موفق؛ قهرمان از دو صندوق، سه شکاف، دو Hazard عبور کرد و Finish را فعال کرد.
- Artifact در GitHub Actions با نام `haft-koocheh-android-debug-apks` بارگذاری شد؛ تست نصب روی گوشی واقعی هنوز انجام نشده است.

## ۷. محدودیت نسخه فعلی

این یک Vertical Slice برای اثبات اتصال Art، Player، موانع، سکه، HUD و پایان مرحله است؛ هنوز نسخه نهایی محصول نیست. ذخیره‌سازی دائمی رکورد، سیستم تنظیمات کامل صدا، موسیقی و افکت‌های نهایی، ده چیدمان کامل بازار، و تست دستگاه در گیت‌های بعدی قرار دارند.

**قانون گزارش‌دهی:** PASSهای CI فقط به Import، آزمون headless و Export همین Build مربوط‌اند. آن‌ها جایگزین بازبینی گرافیکی، تست لمس، اندازه‌گیری عملکرد یا نصب واقعی روی Samsung A16 نیستند؛ این گیت‌ها همچنان Pending هستند.
