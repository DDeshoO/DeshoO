-- مخطط قاعدة البيانات — الطبقة 3 (التخزين)
-- يُنفَّذ تلقائياً عند أول تشغيل لقاعدة فارغة (عبر docker-entrypoint-initdb.d).
--
-- المبدأ (SPEC.md القسم 2 + 8): لا تُنشئ جداول الطبقات اللاحقة قبل الوصول إليها.
-- جدول `items` فقط هو ما تحتاجه الطبقة 1 (الجمع). جداول source_reputation و
-- audit_log موثّقة في SPEC.md (القسم 6) وتُضاف عند تنفيذ الطبقتين 4 و 6.

-- جدول العناصر: كل عنصر مُجمَّع من مصدر مفتوح
CREATE TABLE IF NOT EXISTS items (
    id          SERIAL PRIMARY KEY,
    title       TEXT,
    text        TEXT,
    url         TEXT UNIQUE,           -- يمنع التكرار تلقائياً (نفس الرابط لا يُدرَج مرتين)
    source_id   TEXT,                  -- قيمة ثابتة تعرّف المصدر
    published   TIMESTAMP,             -- وقت النشر الأصلي من المصدر
    collected   TIMESTAMP DEFAULT now(), -- وقت سحب النظام للعنصر
    processed   BOOLEAN DEFAULT false  -- هل عُولج بالـ AI؟ (الطبقة 2)
);

-- فهرس يخدم الاستعلام الشائع: أحدث ما عولج / لم يُعالَج بعد
CREATE INDEX IF NOT EXISTS idx_items_processed ON items (processed);
CREATE INDEX IF NOT EXISTS idx_items_collected ON items (collected DESC);
