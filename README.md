# Claude Montage

مقطع عمودي 9:16 (26 ثانية، 1080×1920، 30fps) بنفس لغة فيديو "مونتاج Claude Opus 5.6":

- عنوان علوي برتقالي صارخ + زوم على كل قطعة
- هوك أبيض وأسود بحبيبات متحركة
- شاشة مقسومة قبل/بعد: يسار أبيض وأسود، يمين لون
- إطار جوال تدخل فيه اللقطة ثم تطلع منه
- رجوع اللون + فلاش في الذروة
- كلمات حركية على الإيقاع
- كارت نهاية بالنِسب

النتيجة: `renders/montage.mp4` (وشريط الإطارات في `preview/`).

## المصدر

فيلم [Tears of Steel](https://www.youtube.com/watch?v=R6MlUcmOul8) — Blender Foundation، رخصة CC-BY 3.0،
وموسيقاه من [Tears-Of-Steel-OST](https://download.blender.org/demo/movies/ToS/Tears-Of-Steel-OST/).

مشغّل YouTube يرفض طلبات GitHub Actions ("Sign in to confirm you're not a bot")، فالسكربت
(`scripts/fetch.sh`) يجرّب كل عملاء yt-dlp ثم يرجع لمرآة الفيلم الرسمية على download.blender.org
— نفس الفيلم، بدون تحقّق.

## البنية

- `index.html` — كومبوزيشن HyperFrames: اللقطات، التايم لاين، النصوص
- `edit/clips.tsv` — اللقطات المختارة من الفيلم (اسم، بداية، نهاية)
- `edit/probe-windows.txt` — المقاطع اللي تنقصّ منها صور الفحص
- `probe/` — صور فحص (contact sheets) من الفيلم للتخطيط
- `.github/workflows/probe.yml` — يسحب الفيلم ويطلع صور الفحص
- `.github/workflows/render.yml` — ينزل اللقطات، يرندر، يرفع MP4 ويرجع شريط إطارات

## التشغيل

كل شيء على GitHub Actions. نص الـcommit يحدد المهمة:

- فيه `[probe]` → يسحب الفيلم ويطلع صور فحص
- فيه `[render]` → ينزل اللقطات ويرندر `renders/montage.mp4` ويرجع `preview/sheet.png`

## التعديل

- تغيير اللقطات: عدّل `edit/clips.tsv` (أوقات الفيلم) و`data-start` / `data-duration` /
  `data-media-start` في `index.html`.
- تغيير النصوص: العناصر `#banner` و`#w1..3` و`#outro` في `index.html`.
- تغيير الطبقات: `#sat` هي طبقة الأبيض والأسود وقصّها هو رجوع اللون، `#grain` الحبيبات،
  `#phone` الإطار، `#flash` الفلاش.
