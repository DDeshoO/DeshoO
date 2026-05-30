# نظام تحليل OSINT ودعم القرار

نظام يحوّل سيل المصادر المفتوحة الفوضوي إلى تنبيهات قليلة موثوقة ومسياقة، يقرؤها
محلل بشري ويتخذ القرار. النظام **يُكبّر المحلل ولا يستبدله**.

الوثيقة المرجعية الكاملة: [`SPEC.md`](./SPEC.md). اقرأها قبل أي تعديل — خصوصاً
الحدود الصارمة (القسم 1) والفلسفة المعمارية (القسم 2): تطوّر تدريجي، طبقة طبقة،
لا هندسة مفرطة.

## الحالة الحالية

| الطبقة | الوصف | الحالة |
|--------|-------|--------|
| العمود الفقري | PostgreSQL + N8N عبر Docker Compose | ✅ جاهز ككود |
| الطبقة 3 (التخزين) | جدول `items` | ✅ `sql/schema.sql` |
| الطبقة 1 (الجمع) | أول workflow: RSS → Postgres | ⏭️ `n8n/01_rss_to_postgres.json` |
| الطبقات 2، 4، 5، 6، 7 | معالجة، تحليل، نقد، حوكمة، عرض | ⏳ لاحقاً (لا تُبنَ قبل أوانها) |

## التشغيل السريع

```bash
# 1) جهّز الأسرار
cp .env.example .env        # ثم عدّل POSTGRES_PASSWORD

# 2) شغّل العمود الفقري
docker compose up -d        # يشغّل osint_postgres (5432) و osint_n8n (5678)

# 3) تحقّق أن جدول items أُنشئ
docker exec -it osint_postgres psql -U osint -d osint_db -c "\d items"
```

## تفعيل الطبقة 1 (أول workflow)

1. افتح N8N على `http://localhost:5678`.
2. أنشئ Credential من نوع **Postgres** باسم `OSINT Postgres`:
   Host=`postgres`، Database=`osint_db`، User=`osint`، Port=`5432`، كلمة المرور من `.env`.
3. **Workflows → Import from File** ← اختر `n8n/01_rss_to_postgres.json`.
4. اربط عقدة Postgres بالـ Credential الذي أنشأته، ثم نفّذ الـ workflow يدوياً مرة (Execute Workflow).

**علامة النجاح:**

```sql
SELECT * FROM items ORDER BY collected DESC LIMIT 10;
```

تُظهر أخباراً حقيقية. عندها فقط انتقل للطبقة التالية (توسيع المصادر، ثم الطبقة 2).

> تذكير: لا تقفز طبقات. كل طبقة لها علامة نجاح — حقّقها قبل الانتقال (SPEC.md القسم 9).
