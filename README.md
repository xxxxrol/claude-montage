# Claude Montage

مقطع عمودي 9:16 بنفس لغة فيديو "مونتاج Claude Opus 5.6":

- عنوان علوي صارخ
- لقطات مقسّمة قبل/بعد (أبيض وأسود بحبيبات ↔ لون)
- قطع حادّة على الإيقاع مع دفعات زوم
- إطار جوال يدخل ويطلع
- رجوع اللون تدريجياً في الذروة

المصدر: [Tears of Steel](https://www.youtube.com/watch?v=R6MlUcmOul8) — Blender Foundation،
رخصة CC-BY 3.0.

## البنية

- `edit/` قرارات المونتاج (اللقطات، التوقيتات، النصوص)
- `probe/` صور فحص من الفيلم للتخطيط
- `.github/workflows/probe.yml` يسحب الفيلم ويعمل contact sheets
- `.github/workflows/render.yml` يبني ويرندر المقطع

## التشغيل

كل شيء يشتغل على GitHub Actions. الـcommit message يحدد المهمة:

- فيه `[probe]` → يسحب الفيلم ويعمل صور الفحص
- فيه `[render]` → ينزل اللقطات المطلوبة ويرندر MP4
