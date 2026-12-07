import 'package:material_ui/material_ui.dart';

// كل ألوان اللوحة هنا. أى لون جديد يتضاف هنا باسمه، وممنوع Color(0x...) جوه الشاشات.
// Sahaba green identity (sampled from the logo). Status/warning colors below stay separate.
const kBrand = Color(0xFF0F6944);
const kBrandSoft = Color(0xFFE3F4EA);
const kBrandMint = Color(0xFFDFF5E9);

// أسطح وحدود
const kScaffold = Color(0xFFF6F7F9);
const kFillSoft = Color(0xFFF4F8F5);
const kBorderSoft = Color(0xFFDDE7E1);
const kInk = Color(0xFF323232);
const kWhite = Color(0xFFFFFFFF);
const kOverlay = Color(0xF0333333);

// سلّم الرمادى (النصوص الثانوية والحدود والأسطح) — بديل Colors.grey وshades بتاعتها
const kInkSoft = Color(0xFF6B6B6B);
const kInkMuted = Color(0xFF8A8A8A);
const kInkFaint = Color(0xFFAEAEAE);
const kLine = Color(0xFFE0E0E0);
const kFill = Color(0xFFF5F5F5);
const kSuccessText = Color(0xFF2B8A3E);
const kOrangeDeep = Color(0xFFC2410C);
const kSlate = Color(0xFF546E7A);
const kVioletDeep = Color(0xFF6D28D9);
const kAmberLine = Color(0xFFFCD34D);
// أسود بشفافية (ظلال وحدود خفيفة) — بديل Colors.black12/26/38
const kScrim12 = Color(0x1F000000);
const kScrim26 = Color(0x42000000);
const kScrim38 = Color(0x61000000);

// ألوان الحالات (المصدر الوحيد: خريطة statusColor تحت بتقرأ من هنا)
const kInfoBlue = Color(0xFF1971C2);
const kPurple = Color(0xFF7048E8);
const kWarn = Color(0xFFF08C00);
const kSuccess = Color(0xFF0CA678);
const kTeal = Color(0xFF0B7285);
const kSuccessDeep = Color(0xFF2F9E44);
const kDanger = Color(0xFFE03131);

// درجات فاتحة/غامقة للشارات والكروت والتقارير
const kAmber = Color(0xFFF59E0B);
const kAmberInk = Color(0xFFB45309);
const kAmberDeep = Color(0xFF92400E);
const kAmberSoft = Color(0xFFFEF3C7);
const kWarnSoft = Color(0xFFFFFBEB);
const kDangerSoft = Color(0xFFFEF2F2);
const kDangerDeep = Color(0xFFB91C1C);
const kSuccessSoft = Color(0xFFECFDF5);
const kViolet = Color(0xFF7C3AED);
const kBlueDeep = Color(0xFF1D4ED8);

const statusColor = {
  'new': kInfoBlue,
  'confirmed': kPurple,
  'preparing': kWarn,
  'ready': kSuccess,
  'out_for_delivery': kTeal,
  'delivered': kSuccessDeep,
  'cancelled': kDanger,
  'expired': kDanger,
  'upcoming': kWarn,
};
