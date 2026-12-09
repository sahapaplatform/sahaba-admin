// 2026-12-09: الافتراضى هو مشروع الإنتاج بالحرف — أى بناء عادى بيكلم الإنتاج.
// البناء التجريبى بس (قناة preview-verify على فرع) هو اللى بيعدّى عناوين الستيدج
// من الـworkflow عن طريق --dart-define، عشان الشاشات الجديدة تتجرب قبل النشر.
const _prodProject = 'https://tarcvpgbkznnpsnyxuth.supabase.co';
const supaUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: _prodProject);
const apiBase = String.fromEnvironment('API_BASE', defaultValue: '$_prodProject/functions/v1/api');
// دالة لوحة التاجر المنفصلة: كود لوحة التاجر بيتولد ويتخزن هناك.
const merchantBase = String.fromEnvironment('MERCHANT_BASE', defaultValue: '$_prodProject/functions/v1/merchant');
// بلاطات الخريطة بتمر على دالة `tiles` عندنا (مش على خادم عام) — ونفس القاعدة:
// الافتراضى إنتاج، والـpreview بس هو اللى بيبعت الستيدج.
const tilesBase = String.fromEnvironment('TILES_BASE', defaultValue: '$_prodProject/functions/v1/tiles');
const anonKey = String.fromEnvironment('ANON_KEY', defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRhcmN2cGdia3pubnBzbnl4dXRoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU4MjMwOTEsImV4cCI6MjExMTM5OTA5MX0.3_xN1JwgCSEawUjKx4bfhFHTArhXNa9_sS1atdW1UBU');
