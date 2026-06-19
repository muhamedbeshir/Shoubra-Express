# Phase 4: Wireframes — Shubra Express

> **Platform:** Enterprise hyperlocal grocery delivery platform
> **Locale:** RTL-first (Arabic), Shubra El Kheima, Egypt
> **Modes:** Single Store (Shubra Express managed) | Multi Vendor (Partner stores)
> **Target:** Customers | Drivers | Store Owners | Admin

---

## Table of Contents

1. [Customer App Wireframes](#customer-app-wireframes)
2. [Driver App Wireframes](#driver-app-wireframes)
3. [Store Dashboard Wireframes](#store-dashboard-wireframes)
4. [Admin Dashboard Wireframes](#admin-dashboard-wireframes)
5. [Mode Variations Summary](#mode-variations-summary)
6. [States Documentation](#states-documentation)
7. [Deliverables & Checklist](#deliverables--checklist)

---

## Customer App Wireframes

### Onboarding Flow

#### Splash Screen

| Property | Specification |
|---|---|
| **Purpose** | Brand intro, app initialization |
| **Background** | Full-screen teal gradient (#00A896 → #028090) |
| **Logo** | Centered Shubra Express logotype + icon (SVG) |
| **Indicator** | Subtle circular loading spinner |
| **Duration** | 2 seconds, auto-transition to Onboarding or Home (if logged in) |

**Layout zones:**
```
┌─────────────────────────┐
│                         │
│                         │
│        [LOGO]          │  ← Center vertically
│     شبرا إكسبرس         │
│                         │
│      ◌ (loading)        │  ← Below logo
│                         │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default | Full brand display, auto-progress |
| Loading | Spinner animates during init checks (auth token, config fetch) |
| Error | If config fails → retry screen with "إعادة المحاولة" button |

---

#### Onboarding Carousel (4 Slides)

| Property | Specification |
|---|---|
| **Purpose** | Introduce value proposition, first-time user education |
| **Slides** | 4 slides, swipeable or dot-navigation |
| **Illustration area** | Top 60% of screen, full-bleed |
| **Text area** | Bottom 40%, white background |

**Slide content:**

| # | Illustration | Headline (Arabic) | Subtitle (Arabic) |
|---|---|---|---|
| 1 | Groceries bag with produce | توصيل البقالة في دقائق | اطلب كل ما تحتاجه من البقالة وأكثر، ويوصلك في أسرع وقت |
| 2 | Map with pins | تغطي شبرا الخيمة بالكامل | خدمتنا متوفرة في جميع أنحاء شبرا الخيمة |
| 3 | Fresh produce | طازج وجودة عالية | نضمن لك أفضل المنتجات الطازجة من أفضل المتاجر |
| 4 | App interface mockup | ابدأ الآن! | أنشئ حسابك واستمتع بتجربة تسوق لا مثيل لها |

**Layout zones (each slide):**
```
┌─────────────────────────┐
│ [Skip]                  │  ← Top-right (RTL: top-left for "تخطي")
│                         │
│ ┌─────────────────────┐ │
│ │   Illustration      │ │  ← Top 60%, full-bleed
│ │   (full-bleed)      │ │
│ └─────────────────────┘ │
│                         │
│     Headline (28px)     │  ← Arabic bold
│     Subtitle (16px)     │  ← Arabic regular
│                         │
│    ○ ● ○ ○              │  ← Dot indicators
│                         │
│          [Next/ابدأ]    │  ← Bottom-right
│                         │
│  [Create Account]       │  ← Slide 4 only
│  [Login]                │  ← Slide 4 only
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default | First slide visible, dot indicator on first |
| Slide transition | Smooth horizontal slide animation |
| Last slide | "ابدأ" button + "Create Account" + "Login" buttons |
| Skipped | Dismiss carousel → Login screen |

---

#### Login Screen

| Property | Specification |
|---|---|
| **Purpose** | Authenticate existing users |
| **Entry** | From Onboarding last slide "Login" or from Profile (logged out) |

**Layout zones (top to bottom):**
```
┌─────────────────────────┐
│ [← Back]                │  ← Top-left (RTL: right arrow)
│                         │
│  ┌───────────────────┐  │
│  │  Illustration     │  │  ← Groceries/shopping icon
│  └───────────────────┘  │
│                         │
│  أهلاً بعودتك           │  ← Heading (Arabic, 24px bold)
│  Welcome Back           │  ← Subheading (English, 14px, gray)
│                         │
│  ┌───────────────────┐  │
│  │ +20 │ ١٠XXXXXXXX  │  │  ← Phone input with country code
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ ●●●●●●●● │ 👁     │  │  ← Password input + visibility toggle
│  └───────────────────┘  │
│                         │
│  [     تسجيل الدخول    ]│  ← Primary teal button, full-width
│                         │
│  نسيت كلمة المرور؟      │  ← Forgot password link
│                         │
│  ─── أو ───             │  ← Divider
│                         │
│  [Google]  [Apple]      │  ← Social login buttons
│                         │
│  ليس لديك حساب؟ سجل الآن │  ← Register link
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default | Empty fields, "Login" button disabled |
| Typing | Input validation (phone format, password min 6 chars) |
| Loading | Button shows spinner, fields disabled |
| Error | Red error text below field: "رقم الهاتف غير صحيح" or "كلمة المرور خطأ" |
| Offline | Banner "لا يوجد اتصال بالإنترنت" + retry |

---

#### OTP Verification Screen

| Property | Specification |
|---|---|
| **Purpose** | Verify phone number via SMS code |
| **Entry** | After Login (if 2FA) or after Register (phone verification) |

```
┌─────────────────────────┐
│ [← Back]                │
│                         │
│  ┌───────────────────┐  │
│  │  SMS icon         │  │
│  └───────────────────┘  │
│                         │
│  أدخل رمز التحقق         │  ← Heading
│  تم إرسال الرقم إلى       │
│  +20 1X XXX XXXX        │  ← Masked phone number
│                         │
│  ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐│
│  │ │ │ │ │ │ │ │ │ │ │ ││  ← 6 individual digit boxes
│  └─┘ └─┘ └─┘ └─┘ └─┘ └─┘│
│                         │
│  إعادة الإرسال بعد 30   │  ← Countdown timer
│  [إعادة إرسال]          │  ← Active after 30s
│                         │
│  [      تحقق           ]│  ← Verify button
│                         │
│  الرمز تلقائياً 🖐      │  ← Auto-read SMS hint
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default | 6 empty boxes, Verify disabled |
| Typing | Auto-advance to next box on digit entry |
| Loading | Verify button shows spinner, verifying animation |
| Success | Auto-navigate to Home or Location Selection (new user) |
| Error | Shake animation on boxes + "رمز غير صحيح" message |
| Resend | Timer counts down from 30s, button grayed out |
| Resend active | "إعادة إرسال" tappable, resends SMS |
| Auto-read | On supported devices, SMS detected → auto-fill |

---

#### Register Screen

| Property | Specification |
|---|---|
| **Purpose** | New user account creation |
| **Entry** | From Onboarding last slide "Create Account" |

```
┌─────────────────────────┐
│ [← Back]                │
│                         │
│  إنشاء حساب جديد         │  ← Heading
│                         │
│  ┌───────────────────┐  │
│  │ الاسم الكامل       │  │  ← Full name (Arabic support)
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ +20 │ ١٠XXXXXXXX  │  │  ← Phone (pre-filled from OTP)
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ البريد الإلكتروني  │  │  ← Email (optional)
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ كلمة المرور  │ 👁 │  │
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ تأكيد كلمة المرور│ 👁 │  │
│  └───────────────────┘  │
│                         │
│  اللغة: [AR] [EN]       │  ← Language toggle
│                         │
│  ☐ أوافق على الشروط     │  ← Terms checkbox
│  ☐ أوافق على الخصوصية   │  ← Privacy checkbox
│                         │
│  [    إنشاء الحساب     ]│  ← Create account button
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default | Empty form, button disabled |
| Validation | Real-time: password match, phone format, name min 2 chars |
| Loading | Spinner on button, form disabled |
| Error | Field-level errors + top-of-form summary |
| Success | Navigate to Location Selection |
| Offline | Offline banner, form disabled |

---

#### Location Selection Screen

| Property | Specification |
|---|---|
| **Purpose** | Set delivery address for orders |
| **Entry** | After registration, or from header address tap |

```
┌─────────────────────────┐
│ ┌─────────────────────┐ │
│ │ 🔍 ابحث عن عنوان   │ │  ← Search bar at top
│ └─────────────────────┘ │
│                         │
│ ┌────────────────────────┐
│ │                        │
│ │     MAP VIEW           │  ← Full-screen map (Google Maps/OSM)
│ │     (full screen)      │
│ │                        │
│ │        📍              │  ← Draggable pin
│ │                        │
│ └────────────────────────┘
│                         │
│  [📍 استخدم موقعي الحالي]│  ← Current location button
│                         │
│  العناوين الحديثة:       │  ← Recent addresses list
│  ┌───────────────────┐  │
│  │ 🏠 المنزل - 15 شارع│ │
│  │   ...             │ │
│  └───────────────────┘  │
│                         │
│  [التوصيل إلى هذا العنوان]│  ← Confirm CTA
│                         │
│  إدخال العنوان يدوياً    │  ← Manual entry link
└─────────────────────────┘
```

**Manual address entry modal:**
- District dropdown (مناطق شبرا الخيمة)
- Street name
- Building number
- Floor / Apartment
- Landmark (optional)
- Label: Home / Work / Other

| State | Behavior |
|---|---|
| Default | Map centered on user location or default (Shubra) |
| Loading | Map placeholder with spinner |
| Search | Address suggestions dropdown with debounce |
| Pin drag | Reverse geocode → update address text |
| Confirm | Save address → navigate to Home |
| Empty (no recent) | "لا توجد عناوين سابقة" message |
| Error | "تعذر العثور على العنوان" + retry |
| GPS off | Dialog: "يرجى تشغيل تحديد الموقع" |

---

### Home Screen

| Property | Specification |
|---|---|
| **Purpose** | Main hub for browsing and discovery |
| **Access** | After login, or from bottom tab "Home" |

**Layout zones (top to bottom):**

```
┌─────────────────────────┐
│  ⏰  📶  🔋            │  ← Zone 1: System status bar
│                         │
│ ┌─────────────────────┐ │
│ │ 📍 ١٥ شارع الجمهورية│🔔│  ← Zone 2: Header
│ │                     │2 │  Delivery address (tappable) + bell badge
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │ 🔍 ابحث عن منتج...  │ │  ← Zone 3: Search bar (tappable)
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │ [BANNER 1] [BANNER2]│ │  ← Zone 4: Promotion carousel
│ │   خصم ٢٠٪          │ │  ~250px height, rounded corners
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │ خضروات │ فواكه │ ألبان│ │  ← Zone 5: Category chips (horizontal scroll)
│ │ مخبوزات │ لحوم │ ... │ │  Icon + label, ~80px height
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │   المتاجر المميزة   │ │  ← Zone 6: Featured Stores (MV) / Popular (SS)
│ │   (horizontal row)  │ │
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │   موصى به لك        │ │  ← Zone 7: Recommended row (personalized)
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │   متاجر قريبة       │ │  ← Zone 8: Nearby Stores (MV) / Shop by Category (SS)
│ │   (vertical list)   │ │
│ └─────────────────────┘ │
│                         │
│ [🏠] [🔍] [📋] [❤️] [👤]│  ← Zone 9: Bottom tab bar (5 tabs)
└─────────────────────────┘
```

**Bottom tab navigation:**

| Tab | Icon | Label (AR) | Label (EN) | Screen |
|---|---|---|---|---|
| 1 | 🏠 | الرئيسية | Home | Home |
| 2 | 🔍 | البحث | Search | Search |
| 3 | 📋 | الطلبات | Orders | Order History |
| 4 | ❤️ | المفضلة | Favorites | Favorites |
| 5 | 👤 | حسابي | Profile | Profile |

**Single Store Mode variations (Zone 6 & 8):**
- Zone 6: "الأكثر طلباً" (Most Requested) — horizontal product row
- Zone 8: "تسوق حسب القسم" (Shop by Department) — category grid

| State | Behavior |
|---|---|
| Populated | All zones visible, content loaded |
| Loading | Skeleton cards for each zone (shimmer animation) |
| Empty (first visit) | Onboarding prompt card, "أضف عنوان للتوصيل" CTA |
| Error | Toast "حدث خطأ في التحميل" + retry per zone |
| Offline | Top banner "أنت غير متصل" — cached data shown |
| Scrolled | Header collapses, search bar sticky at top |

---

### Stores Screen (Multi Vendor Mode Only)

| Property | Specification |
|---|---|
| **Purpose** | Browse all partner stores |
| **Access** | Bottom tab "Stores" or from Home "View All" |

```
┌─────────────────────────┐
│ [←]  جميع المتاجر       │  ← Header with back arrow
│                         │
│ ┌─────────────────────┐ │
│ │ الكل | المسافة |    │ │  ← Filter chips (horizontal scroll)
│ │ التقييم | التخفيضات │ │
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │ [Map] | [Grid]      │ │  ← View toggle (map/list)
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │ [Store Card]        │ │  ← Vertical list or 2-column grid
│ │  Logo  │ اسم المتجر │ │
│ │  ⭐ 4.5 (120)       │ │
│ │  ٢٠-٣٠ دقيقة • ١٥ ج  │ │
│ │  التوصيل مجاني       │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ [Store Card]        │ │
│ │ ...                 │ │
│ └─────────────────────┘ │
│                         │
│ (infinite scroll)       │
└─────────────────────────┘
```

**Store card specification:**

| Element | Detail |
|---|---|
| Store logo | Circular avatar, 48×48px |
| Store name | Arabic, bold, 16px |
| Category tags | Small pills below name |
| Rating | Stars icon + numeric + review count |
| Delivery time | "XX-YY دقيقة" (minutes) |
| Delivery fee | "XX ج.م" or "مجاني" (free) |
| Minimum order | "الحد الأدنى: XX ج.م" |
| Promo badge | Red/green badge on top-right corner |

**Map view:** Full-screen map with store pins. Tap pin → store mini-card popup.

| State | Behavior |
|---|---|
| Populated | Store cards loaded, infinite scroll |
| Loading | Skeleton cards (6 shimmer placeholders) |
| Empty | "لا توجد متاجر متاحة حالياً" + illustration + retry |
| Error | "حدث خطأ، حاول مرة أخرى" + retry button |
| Filters active | Cards filtered, active filter highlighted |
| No results | "لا توجد نتائج للتصفية الحالية" + clear filters link |
| End of list | "لقد وصلت إلى النهاية" message |

---

### Store Details Screen

| Property | Specification |
|---|---|
| **Purpose** | Browse a specific store's products |
| **Entry** | Tap store card from Home or Stores screen |

```
┌─────────────────────────┐
│ ┌─────────────────────┐ │
│ │    Cover Image      │ │  ← Zone 1: Store header (~200px)
│ │  [←]        [🔗]   │ │  Back arrow + Share
│ │       [Logo]        │ │  Logo overlay at bottom
│ └─────────────────────┘ │
│                         │
│  اسم المتجر             │  ← Store name (Arabic, 20px bold)
│  ⭐ 4.5 | خضروات، فواكه│  ← Rating + category tags
│                         │
│  ┌───────────────────┐  │  ← Zone 2: Info bar (horizontal)
│  │ 🕐 ٢٠-٣٠ دقيقة   │  │  Delivery time
│  │ 💰 ١٥ ج.م توصيل   │  │  Delivery fee
│  │ 📍 ٢.٥ كم         │  │  Distance
│  │ 📋 ٥٠ ج.م حد أدنى │  │  Minimum order
│  └───────────────────┘  │
│                         │
│ ┌─────────────────────┐ │  ← Zone 3: Store search
│ │ 🔍 ابحث في المتجر  │ │
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │  ← Zone 4: Category pills (horizontal scroll)
│ │ الكل | خضروات | فواكه│ │
│ │ ألبان | لحوم | ...  │ │
│ └─────────────────────┘ │
│                         │
│ ┌──────┐ ┌──────┐      │  ← Zone 5: Product grid (2 columns)
│ │ صورة │ │ صورة │      │
│ │ منتج  │ │ منتج  │      │
│ │ اسم   │ │ اسم   │      │
│ │ وزن   │ │ وزن   │      │
│ │ ٢٠ ج  │ │ ٣٥ ج  │      │
│ │ [+/−]│ │ [+/−]│      │
│ └──────┘ └──────┘      │
│ ┌──────┐ ┌──────┐      │
│ │ ...  │ │ ...  │      │
│ └──────┘ └──────┘      │
│                         │
│ ┌─────────────────────┐ │  ← Zone 6: Active cart bar (conditional)
│ │ 🛒 ٣ سلع | ٧٥ ج.م  │ │  Appears when items in cart
│ │ [   عرض السلة      ]│ │
│ └─────────────────────┘ │
└─────────────────────────┘
```

**Product card (grid item):**

```
┌─────────────┐
│ ┌─────────┐ │
│ │  Image  │ │  ← 1:1 aspect ratio
│ │         │ │
│ └─────────┘ │
│ اسم المنتج   │  ← Arabic, 14px
│ ١ كجم       │  ← Unit/weight, 12px gray
│ ٢٥ ج.م      │  ← Price, 16px bold, teal
│ [+/−]       │  ← Add to cart / quantity selector
└─────────────┘
```

| State | Behavior |
|---|---|
| Populated | Header, categories, products displayed |
| Loading | Skeleton header, skeleton product grid |
| Empty category | "لا توجد منتجات في هذا القسم" + illustration |
| Error | "فشل تحميل المنتجات" + retry |
| Category active | Highlighted pill, filtered products |
| Cart active | Cart bar appears at bottom with count + total |
| End of list | "لا توجد المزيد من المنتجات" |

---

### Product Details Screen

| Property | Specification |
|---|---|
| **Purpose** | View product details and add to cart |
| **Entry** | Tap product card from Store Details or Search |

```
┌─────────────────────────┐
│ ┌─────────────────────┐ │
│ │   Image Gallery     │ │  ← Zone 1: ~300px, swipeable
│ │  [←]        [🔗]   │ │  Back + Share
│ │  ○ ● ○ ○           │ │  Dot indicators
│ └─────────────────────┘ │
│                         │
│  اسم المنتج             │  ← Product name (Arabic, 22px bold)
│  العلامة التجارية       │  ← Brand (optional, 14px gray)
│  الوحدة: ١ كجم          │  ← Unit/weight
│  ⭐ 4.5 (٣٢ تقييم)     │  ← Rating + count
│                         │
│  المقاس/الوزن:          │  ← Variation selector
│  [١كجم] [٥٠٠جم] [٢٥٠جم] │  Chip selector
│                         │
│  الكمية:                │  ← Quantity selector
│  [−]  ١  [+]           │  With stock limit indicator
│  (متوفر: ١٠ قطع)       │
│                         │
│  ┌───────────────────┐  │
│  │  [إضافة إلى السلة] │  │  ← Full-width CTA (teal)
│  │      ٢٥ ج.م       │  │
│  └───────────────────┘  │
│                         │
│  ▼ الوصف                │  ← Collapsible section
│  وصف المنتج بالعربية... │
│                         │
│  ▼ المعلومات الغذائية   │  ← Collapsible (if applicable)
│  السعرات: ...           │
│                         │
│  منتجات مشابهة:        │  ← Horizontal scroll row
│  [Prod] [Prod] [Prod]  │
│                         │
│                         │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | Full product details visible |
| Loading | Skeleton layout (image placeholder + text lines) |
| Error | "فشل تحميل تفاصيل المنتج" + retry |
| Variation selected | Price updates, image may change |
| Max quantity | [+] button disabled, "الحد الأقصى" tooltip |
| Added to cart | Button shows "تمت الإضافة ✓" briefly, then reverts |
| Out of stock | Button disabled, "غير متوفر" label |
| Offline | Cached product info (if previously loaded) |

---

### Search Screen

| Property | Specification |
|---|---|
| **Purpose** | Search products and stores across the platform |
| **Access** | Bottom tab "Search" or tap search bar from Home |

```
┌─────────────────────────┐
│ ┌─────────────────────┐ │
│ │ 🔍 ابحث عن منتج... │ │  ← Auto-focused search bar
│ │               [✕]  │ │  Clear button
│ └─────────────────────┘ │
│                         │
│  عمليات البحث الأخيرة:  │  ← Recent searches section
│  [خضروات ✕] [لبن ✕]    │  Horizontal removable chips
│  [مسح الكل]             │  Clear all link
│                         │
│  الأكثر تداولاً:        │  ← Trending searches
│  🔥 طماطم               │  List items
│  🔥 خيار                │
│  🔥 تفاح                │
│                         │
│  ──── أو ابحث عن ────  │
│                         │
│  Categories quick links │  ← Browse by category
│  [خضروات] [فواكه] [...] │
│                         │
└─────────────────────────┘
```

**Results view (after search query):**

```
┌─────────────────────────┐
│ ┌─────────────────────┐ │
│ │ 🔍 طماطم        [✕]│ │  ← Search bar with query
│ └─────────────────────┘ │
│                         │
│  النتائج: ٢٤           │  ← Result count
│                         │
│ ┌─────────────────────┐ │
│ │ الكل | خضروات |     │ │  ← Filter chips
│ │ السعر | التقييم     │ │
│ └─────────────────────┘ │
│                         │
│  الترتيب: [الأكثر صلة ▼]│  ← Sort dropdown
│                         │
│ ┌──────┐ ┌──────┐      │
│ │ Prod │ │ Prod │      │  ← 2-column grid (same as store grid)
│ └──────┘ └──────┘      │
│ ┌──────┐ ┌──────┐      │
│ │ Prod │ │ Prod │      │
│ └──────┘ └──────┘      │
│                         │
│  المتاجر:               │  ← Store results (Multi Vendor)
│  ┌───────────────────┐  │
│  │ Store card        │  │
│  └───────────────────┘  │
│                         │
│ (infinite scroll)       │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Default (pre-search) | Recent searches + trending + category links |
| Typing | Real-time suggestions dropdown (debounced 300ms) |
| Results | Product grid + store results (MV) with filters |
| Loading | Skeleton grid (8 product placeholders) |
| Empty | "لا توجد نتائج لـ 'xyz'" + suggestions list + "جرّب البحث عن..." |
| Error | "حدث خطأ في البحث" + retry |
| Filter active | Results filtered, active filter highlighted |
| No filter results | "لا توجد نتائج للتصفية" + clear filters |

**Multi Vendor vs Single Store:**
- Multi Vendor: Results include store names, "من متجر X" on each product
- Single Store: Results are products only, no store attribution

---

### Cart Screen

| Property | Specification |
|---|---|
| **Purpose** | Review and manage cart items before checkout |
| **Access** | Tap cart bar (any screen) or from bottom tab "Orders" → Cart |

```
┌─────────────────────────┐
│  سلة التسوق             │  ← Header
│                         │
│ ┌─────────────────────┐ │  ← Grouped by store (Multi Vendor)
│ │ 🏪 اسم المتجر       │ │  Store header
│ │ ┌─────────────────┐ │ │
│ │ │🖼️  منتج 1  [−]١[+]│ │ │  Product row
│ │ │    ٢٥ ج.م        │ │ │  Image + name + qty + price
│ │ │           [🗑️]  │ │ │  Swipe/trash to delete
│ │ └─────────────────┘ │ │
│ │ ┌─────────────────┐ │ │
│ │ │🖼️  منتج 2  [−]٢[+]│ │ │
│ │ │    ٣٠ ج.م        │ │ │
│ │ │           [🗑️]  │ │ │
│ │ └─────────────────┘ │ │
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │  ← Promo code section
│ │ 🔖 [أدخل كود الخصم] │ │
│ │     [تطبيق]         │ │
│ └─────────────────────┘ │
│  ─── أو ───             │
│  [قسيمة ٢٠٪] [قسيمة ١٥ج]│  ← Applied coupons chips
│                         │
│  ┌───────────────────┐  │  ← Order summary
│  │ المجموع الفرعي  │  │
│  │ ٨٠ ج.م            │  │
│  │ رسوم التوصيل  ١٥ ج│  │
│  │ الخصم        -١٠ ج│  │
│  │ ────────────────  │  │
│  │ الإجمالي    ٨٥ ج  │  │  ← Bold
│  └───────────────────┘  │
│                         │
│  ⚠ الحد الأدنى ٥٠ ج.م  │  ← Minimum order warning (if below)
│  متبقي ٢٠ ج.م           │
│                         │
│  [    إتمام الطلب      ]│  ← Checkout button (disabled if below min)
│     الإجمالي: ٨٥ ج.م    │
└─────────────────────────┘
```

**Multi Vendor cart considerations:**
- Items grouped by store with per-store subtotals
- Per-store delivery fees
- Per-store minimum order warnings
- Consolidated total at bottom

| State | Behavior |
|---|---|
| Populated | Items listed with quantities, summary visible |
| Empty | 🛒 illustration + "سلتك فارغة" + "ابدأ التسوق" button → Home |
| Loading | Spinner overlay while syncing cart |
| Updating | Quantity change → subtle update animation |
| Item removed | Slide-out animation, toast "تم حذف المنتج" |
| Below minimum | Warning message, checkout button disabled, remaining amount shown |
| Promo applied | Discount line appears, total recalculated |
| Promo invalid | Red error "كود الخصم غير صالح" |
| Offline | Cached cart data, checkout disabled with "أنت غير متصل" |

---

### Checkout Flow (Multi-step)

**Step 1 — Address Selection**

```
┌─────────────────────────┐
│ [←]  عنوان التوصيل      │  ← Step 1 of 4 header
│  ────●────○────○────○   │  ← Step indicator
│                         │
│  العناوين المحفوظة:     │
│  ☑ 🏠 المنزل           │  ← Saved address selected
│     ١٥ شارع الجمهورية   │
│     شبرا الخيمة         │
│                         │
│  ○ 🏢 العمل             │  ← Unselected address
│     ...                 │
│                         │
│  [+ إضافة عنوان جديد]   │  ← Add new address
│                         │
│  ┌───────────────────┐  │
│  │     Mini Map      │  │  ← Location pin for accuracy
│  └───────────────────┘  │
│                         │
│  تعليمات التوصيل:       │
│  ┌───────────────────┐  │
│  │ (اختياري) ...     │  │  ← Optional delivery notes
│  └───────────────────┘  │
│                         │
│  [    متابعة           ]│  ← Next step button
└─────────────────────────┘
```

**Step 2 — Delivery Time**

```
┌─────────────────────────┐
│ [←]  وقت التوصيل        │
│  ────●────●────○────○   │
│                         │
│  متى تريد الاستلام؟     │
│                         │
│  [اليوم] [غداً] [بعد غد]│  ← Date toggle
│                         │
│  الفترات المتاحة:       │
│  [ASAP]                 │  ← ASAP if within 1 hour
│  [٤-٥ م] [٥-٦ م] [٦-٧]│  ← Time slot chips
│  [٧-٨ م] [٨-٩ م]       │
│                         │
│  ⏰ الوقت المقدر: ٣٠-٤٥│  ← Estimated delivery
│                         │
│  [    متابعة           ]│
└─────────────────────────┘
```

**Step 3 — Payment**

```
┌─────────────────────────┐
│ [←]  طريقة الدفع        │
│  ────●────●────●────○   │
│                         │
│  اختر طريقة الدفع:      │
│                         │
│  ☑ 💵 الدفع عند الاستلام│  ← COD option
│     [تفضل فئة محددة:    │  ← Exact change toggle
│      ☐ نعم]             │
│                         │
│  ○ 💳 بطاقة ائتمان      │  ← Card option
│     ***٤٢٤٢             │
│     [+ إضافة بطاقة]     │
│                         │
│  ○ 💰 المحفظة           │  ← Wallet option
│     الرصيد: ١٢٠ ج.م     │
│                         │
│  ○ 🎁 نقاط الولاء       │  ← Loyalty points
│     النقاط: ٥٠٠         │
│                         │
│  ┌───────────────────┐  │
│  │ ملخص الطلب        │  │
│  │ المجموع: ٨٥ ج.م   │  │
│  └───────────────────┘  │
│                         │
│  [    متابعة           ]│
└─────────────────────────┘
```

**Step 4 — Review & Place**

```
┌─────────────────────────┐
│ [←]  مراجعة الطلب       │
│  ────●────●────●────●   │
│                         │
│  🏪 اسم المتجر          │
│  ┌───────────────────┐  │
│  │ 🖼️ منتج × ١   ٢٥ج│  │
│  │ 🖼️ منتج × ٢   ٣٠ج│  │
│  └───────────────────┘  │
│                         │
│  📍 العنوان: ١٥ شارع...│
│  🕐 التوصيل: ASAP       │
│  💳 الدفع: عند الاستلام │
│                         │
│  ┌───────────────────┐  │
│  │ الإجمالي    ٨٥ ج  │  │
│  └───────────────────┘  │
│                         │
│  ☐ أوافق على الشروط     │  ← Terms agreement
│                         │
│  [  تأكيد الطلب       ]│  ← Place order (primary)
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | All steps navigable, data filled |
| Address missing | Step 1: prompt to add address |
| No time slots | Step 2: "لا توجد فترات متاحة" for selected date |
| Payment error | Step 3: card validation failure |
| Placing order | Step 4: button loading spinner |
| Success | → Order Confirmation screen |
| Error | Toast with error message, stays on current step |
| Back | Returns to previous step, data preserved |

---

### Order Confirmation Screen

| Property | Specification |
|---|---|
| **Purpose** | Confirm successful order placement |
| **Access** | After successful checkout |

```
┌─────────────────────────┐
│                         │
│    ┌───────────────┐    │
│    │  ✅ (animation)│    │  ← Success animation (checkmark/confetti)
│    └───────────────┘    │
│                         │
│  تم تأكيد الطلب!        │  ← Heading
│                         │
│  رقم الطلب: #SE-12345   │  ← Order number (copyable)
│                         │
│  الوقت المقدر:          │
│  ٣٠-٤٥ دقيقة           │  ← Estimated delivery
│                         │
│  ┌───────────────────┐  │
│  │ [تتبع الطلب]      │  │  ← Live tracking button
│  └───────────────────┘  │
│                         │
│  ┌───────────────────┐  │
│  │ 📋 تفاصيل الطلب   │  │  ← Collapsible order summary
│  │ ...               │  │
│  └───────────────────┘  │
│                         │
│  [متابعة التسوق]        │  ← Continue shopping → Home
│                         │
│  🔔 فعل الإشعارات       │  ← Push notification prompt (if not granted)
│  [تفعيل] [لاحقاً]       │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Success | Animation plays, order info displayed |
| Notif prompt | Shown once if notification permission not granted |

---

### Live Order Tracking Screen

| Property | Specification |
|---|---|
| **Purpose** | Real-time order tracking and driver communication |
| **Access** | From Order Confirmation → "تتبع الطلب" or from Orders list |

```
┌─────────────────────────────────────┐
│ ┌─────────────────────────────────┐ │
│ │                                 │ │
│ │         MAP VIEW                │ │  ← Full-screen map
│ │                                 │ │
│ │   🏪 (store)                    │ │
│ │         ───────── 🚗 ───── 📍  │ │  ← Route polyline
│ │                                 │ │
│ │                         (home)  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │  ← Top card (driver info)
│ │ 🧑 محمد علي          ⭐ 4.8   │ │
│ │ 🚗 سيارة هيونداي       [📞][💬]│ │  Call + Chat buttons
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │  ← Order status timeline
│ │ ✅ تم الطلب                     │ │
│ │ ✅ قيد التحضير                 │ │
│ │ ⏳ تم الاستلام                 │ │  ← In progress
│ │ ☐ في الطريق إليك              │ │
│ │ ☐ تم التوصيل                   │ │
│ └─────────────────────────────────┘ │
│                                     │
│  ⏰ ١٢ دقيقة متبقية                │  ← Large timer
│                                     │
│  [إلغاء الطلب]                      │  ← Only before "Being Prepared"
│  [مشاركة التتبع]                    │  ← Share tracking link
└─────────────────────────────────────┘
```

| State | Behavior |
|---|---|
| Order placed | Map shows store pin only, "جارٍ البحث عن مندوب" |
| Preparing | Map shows store pin, "يتم تحضير طلبك" |
| Picked up | Driver pin appears on map, route drawn |
| On the way | Moving driver pin, ETA updates in real-time |
| Delivered | "تم التوصيل ✓" screen with rating prompt |
| Cancelled | "تم إلغاء الطلب" with reason + support link |
| Error | Map fallback, "تعذر تحميل الخريطة" |
| Driver chat | Opens in-app chat with driver |
| Share | Generates shareable tracking link |

---

### Profile Screen

| Property | Specification |
|---|---|
| **Purpose** | User account management |
| **Access** | Bottom tab "Profile" |

```
┌─────────────────────────┐
│                         │
│   ┌─────────────────┐   │
│   │   Avatar (🖼️)   │   │  ← Profile photo (editable)
│   └─────────────────┘   │
│   محمد أحمد             │  ← Name
│   +20 100 123 4567     │  ← Phone
│   user@email.com       │  ← Email
│                         │
│ ─── الحساب ───          │
│ 👤 تعديل الملف الشخصي   │  → Edit Profile
│ 📍 العناوين             │  → Addresses
│ 💳 طرق الدفع            │  → Payment Methods
│ 🌐 اللغة: العربية       │  → Language selection
│                         │
│ ─── المالية ───         │
│ 💰 المحفظة: ١٢٠ ج.م     │  → Wallet
│ 🎟️ الكوبونات            │  → Coupons
│ ⭐ نقاط الولاء: ٥٠٠     │  → Loyalty Points
│ 👥 برنامج الإحالة        │  → Referral Program
│                         │
│ ─── النشاط ───          │
│ 📋 طلباتي               │  → Order History
│ ❤️ المفضلة              │  → Favorites
│ 🔔 الإشعارات            │  → Notifications
│                         │
│ ─── الدعم ───           │
│ 💬 الدردشة مع الدعم     │  → Support Chat
│ 📖 مركز المساعدة        │  → Help Center
│                         │
│ ─── قانوني ───          │
│ ℹ️ عن التطبيق           │  → About
│ 📜 الشروط والأحكام      │  → Terms
│ 🔒 سياسة الخصوصية       │  → Privacy
│                         │
│  [    تسجيل الخروج     ]│  ← Red button, confirmation dialog
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | All sections visible with user data |
| Loading | Skeleton profile layout |
| Logout | Dialog: "هل أنت متأكد من تسجيل الخروج؟" [إلغاء] [تسجيل خروج] |

---

### Orders List Screen

| Property | Specification |
|---|---|
| **Purpose** | View order history |
| **Access** | Bottom tab "Orders" or Profile → "طلباتي" |

```
┌─────────────────────────┐
│  طلباتي                  │  ← Header
│                         │
│ [الكل] [جاري] [تم] [ملغي]│  ← Status filter tabs
│                         │
│ ┌─────────────────────┐ │
│ │ #SE-12345  ● قيد التوصيل│  ← Order card
│ │ 🏪 متجر الخضروات    │ │
│ │ 🕐 ٣٠-٤٥ دقيقة     │ │
│ │ 💰 ٨٥ ج.م           │ │
│ │ [تتبع]              │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ #SE-12340  ✓ تم التوصيل│
│ │ 🏪 متجر الفواكه     │ │
│ │ 📅 ١٠ يونيو ٢٠٢٦   │ │
│ │ 💰 ٦٠ ج.م           │ │
│ │ [أعد الطلب]  [تقييم]│ │
│ └─────────────────────┘ │
│                         │
│ (infinite scroll)       │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | Order cards with status badges |
| Empty (no orders) | 📋 illustration + "لا توجد طلبات بعد" + "ابدأ التسوق" |
| Loading | Skeleton cards |
| Filtered | Orders filtered by status, active tab highlighted |
| End of list | "لا توجد طلبات أقدم" |

---

### Favorites Screen

| Property | Specification |
|---|---|
| **Purpose** | View saved/liked products and stores |
| **Access** | Bottom tab "Favorites" |

```
┌─────────────────────────┐
│  المفضلة                 │  ← Header
│                         │
│ [المنتجات] [المتاجر]    │  ← Tab toggle
│                         │
│ ┌──────┐ ┌──────┐      │  ← Product grid (2 columns)
│ │ Prod │ │ Prod │      │  Same card as store details
│ └──────┘ └──────┘      │
│ ┌──────┐ ┌──────┐      │
│ │ Prod │ │ Prod │      │
│ └──────┘ └──────┘      │
│                         │
│ (or store list)         │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | Products or stores in grid |
| Empty | ❤️ illustration + "لا توجد مفضلات بعد" + "استكشف المنتجات" |
| Loading | Skeleton grid |

---

### Notifications Screen

| Property | Specification |
|---|---|
| **Purpose** | View all push notifications |
| **Access** | Profile → "الإشعارات" or header bell icon |

```
┌─────────────────────────┐
│ [←]  الإشعارات          │  ← Header
│                         │
│ ┌─────────────────────┐ │
│ │ 🛵 طلبك في الطريق   │ │  ← Notification card
│ │ طلب #SE-12345 في    │ │
│ │ الطريق إليك         │ │
│ │  منذ ٥ دقائق        │ │  ← Relative time
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 🎉 خصم ٢٠٪          │ │
│ │ على أول طلب!        │ │
│ │  منذ ساعة           │ │
│ └─────────────────────┘ │
│                         │
│ (infinite scroll)       │
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | Notification list with icons |
| Empty | 🔔 illustration + "لا توجد إشعارات" |
| Unread | Blue dot indicator on unread items |

---

## Driver App Wireframes

### Driver Dashboard

| Property | Specification |
|---|---|
| **Purpose** | Main hub for driver operations |
| **Access** | After driver login |

```
┌─────────────────────────┐
│  🧑 محمد علي           │  ← Greeting
│                         │
│  ┌───────────────────┐  │  ← Status toggle (large pill)
│  │ 🟢 متصل           │  │  Green when online
│  │ [غير متصل]        │  │  Gray when offline
│  └───────────────────┘  │
│                         │
│  ┌────┐ ┌────┐ ┌────┐ ┌───┐ │  ← Quick stats row
│  │٢٥٠ج│ │ ١٢ │ │ ٤س │ │٤.٨│ │
│  │اليوم│ │رحلات│ │ساعات│ │تقييم│
│  └────┘ └────┘ └────┘ └───┘ │
│                         │
│  أرباح اليوم:           │
│  ٢٥٠ ج.م                │  ← Large prominent number
│                         │
│  ┌───────────────────┐  │  ← Earnings breakdown
│  │ توصيل:  ٢٠٠ ج.م  │  │
│  │ إكرامية: ٣٠ ج.م  │  │
│  │ مكافأة:  ٢٠ ج.م  │  │
│  └───────────────────┘  │
│                         │
│  ┌───────────────────┐  │  ← Performance tips card
│  │ 💡 أوقات الذروة   │  │  Contextual tips
│  │ ٥-٨ مساءً         │  │
│  └───────────────────┘  │
│                         │
│  [📋] [📊] [👤]         │  ← Bottom tabs: Dashboard, Orders, Profile
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Online | Green pill, receiving order pings |
| Offline | Gray pill, no orders |
| Loading | Skeleton stats |
| First time | "أكمل ملفك لتتمكن من العمل" prompt |

---

### Incoming Order Screen

| Property | Specification |
|---|---|
| **Purpose** | Receive and respond to new order assignments |
| **Trigger** | Full-screen takeover when online + order available |

```
┌─────────────────────────┐
│                         │
│  🛵 طلب جديد!           │  ← Heading with animation
│                         │
│  ┌───────────────────┐  │
│  │ 🏪 متجر الخضروات  │  │  ← Store name + distance
│  │ 📍 ١.٥ كم         │  │
│  └───────────────────┘  │
│                         │
│  عدد المنتجات: ٥        │
│  قيمة الطلب: ٨٥ ج.م    │
│                         │
│  أرباح متوقعة:          │
│  توصيل: ١٥ ج.م          │
│  إكرامية: ٥ ج.م         │
│  ─────────────          │
│  المجموع: ٢٠ ج.م        │
│                         │
│  الوقت المقدر:          │
│  الاستلام → التوصيل     │
│  ٢٠-٣٠ دقيقة            │
│                         │
│  ┌───────────────────┐  │
│  │  ⏱ ٢٥            │  │  ← Countdown timer (30s)
│  └───────────────────┘  │
│                         │
│  [🔴 رفض]  [🟢 قبول]   │  ← Decline / Accept (large buttons)
│                         │
│  🔊 (ringing sound)     │  ← Audio alert
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| New order | Full-screen takeover, timer starts |
| Timer running | Visual countdown, ringing |
| < 10s | Timer turns red, urgency animation |
| Accepted | → Order Details screen, "تم قبول الطلب" toast |
| Declined | Dismiss, back to Dashboard |
| Timeout | Auto-decline, "انتهى الوقت" message |
| Sound | Ringtone plays, can be muted via toggle |

---

### Order Details & Navigation

| Property | Specification |
|---|---|
| **Purpose** | Manage active order — pickup, delivery, completion |
| **Access** | After accepting order, or from Orders list |

```
┌─────────────────────────┐
│ [←]  تفاصيل الطلب       │
│  #SE-12345             │
│                         │
│ ┌─────────────────────┐ │
│ │ 🏪 متجر الخضروات    │ │  ← Store info
│ │ 📍 ١٥ شارع الجمهورية│ │
│ │ 📞 ٠١٠XXX          │ │
│ │ [🧭 توجه إلى المتجر] │ │  ← Navigate button (opens Maps/Waze)
│ └─────────────────────┘ │
│                         │
│  المنتجات (٥):          │
│ ┌─────────────────────┐ │
│ │ 🥕 جزر × ٢          │ │
│ │ 🍅 طماطم × ١        │ │
│ │ 🧅 بصل × ٢          │ │
│ └─────────────────────┘ │
│                         │
│  [وصلت إلى المتجر]      │  ← Arrival button
│                         │
│  ── بعد التأكيد ──      │
│                         │
│ ┌─────────────────────┐ │
│ │ 👤 محمد أحمد        │ │  ← Customer info
│ │ 📍 ٢٠ شارع النصر    │ │  ← Dropoff address
│ │ 📞 ٠١٢XXX          │ │
│ │ [🧭 توجه إلى العميل] │ │  ← Navigate button
│ └─────────────────────┘ │
│                         │
│  [تم الاستلام]          │  ← Confirm pickup (after verification)
│  [وصلت إلى العميل]      │  ← Mark arrival
│                         │
│  إذا كان الدفع عند الاستلام: │
│  المبلغ المستلم:        │
│  ┌───────────────────┐  │
│  │ ٨٥ ج.م [💰]      │  │  ← Enter amount received
│  └───────────────────┘  │
│                         │
│  [إتمام التوصيل]        │  ← Complete delivery
└─────────────────────────┘
```

| Flow step | Action |
|---|---|
| 1 | Navigate to store (opens external map) |
| 2 | Tap "وصلت إلى المتجر" (Arrived at store) |
| 3 | Confirm pickup (scan or manual) |
| 4 | Navigate to customer |
| 5 | Tap "وصلت إلى العميل" (Arrived at customer) |
| 6 | Collect payment (if COD), enter amount |
| 7 | Tap "إتمام التوصيل" (Complete delivery) |

| State | Behavior |
|---|---|
| Accepted | Store info + items shown |
| Arrived at store | Button turns green "✅ تم الوصول" |
| Picked up | Customer info revealed, navigation buttons active |
| Arrived at customer | Delivery complete button active |
| COD | Amount input shown, required before complete |
| Completed | → Earnings update, "تم التوصيل ✓" + rate customer prompt |
| Error | "تعذر إكمال العملية" + retry |

---

### Earnings Screen

| Property | Specification |
|---|---|
| **Purpose** | View driver earnings and payout history |
| **Access** | Dashboard bottom tab or Profile → "الأرباح" |

```
┌─────────────────────────┐
│  الأرباح                 │  ← Header
│                         │
│  أرباح اليوم:           │
│  ٢٥٠ ج.م                │  ← Large number
│                         │
│  [اليوم] [الأسبوع] [الشهر]│  ← Period toggle
│                         │
│  ┌───────────────────┐  │  ← Earnings breakdown
│  │ رسوم التوصيل: ٢٠٠ج│  │
│  │ إكرامية: ٣٠ج      │  │
│  │ مكافآت: ٢٠ج       │  │
│  │ تعديلات: ٠ج       │  │
│  └───────────────────┘  │
│                         │
│  ┌───────────────────┐  │  ← Bar chart
│  │ ██ ███ █ ███ ██   │  │  Daily/weekly/monthly
│  │ ٢١ ٢٢ ٢٣ ٢٤ ٢٥   │  │
│  └───────────────────┘  │
│                         │
│  سجل المدفوعات:        │
│  ┌───────────────────┐  │
│  │ ١٠ يونيو ٢٠٢٦  ٢٥٠ج│  │  ← Payout list
│  │ حالة: مدفوع ✅    │  │
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ ٣ يونيو ٢٠٢٦  ٢٠٠ج│  │
│  │ حالة: معلق ⏳     │  │
│  └───────────────────┘  │
│                         │
│  [سحب الأرباح]          │  ← Withdraw button
└─────────────────────────┘
```

| State | Behavior |
|---|---|
| Populated | Earnings, chart, history visible |
| Loading | Skeleton numbers + chart |
| Empty (new driver) | "لا توجد أرباح بعد. ابدأ باستلام الطلبات!" |
| Withdraw | Opens withdrawal method selection (bank / wallet) |

---

### Driver Orders List

| Property | Specification |
|---|---|
| **Purpose** | View active and past orders |
| **Access** | Bottom tab "Orders" |

```
┌─────────────────────────┐
│  طلباتي                  │  ← Header
│                         │
│ [جاري] [مكتمل] [ملغي]   │  ← Filter tabs
│                         │
│ ┌─────────────────────┐ │
│ │ 🟢 جارٍ              │ │  ← Active order
│ │ #SE-12345           │ │
│ │ متجر الخضروات        │ │
│ │ التوصيل إلى: ١٥ شارع│ │
│ │ [عرض التفاصيل]      │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ ✅ مكتمل            │ │  ← Completed order
│ │ #SE-12340           │ │
│ │ ١٠ يونيو ٢٠٢٦      │ │
│ │ ٢٥ ج.م أرباح       │ │
│ └─────────────────────┘ │
└─────────────────────────┘
```

---

## Store Dashboard Wireframes

### Store Dashboard Home

| Property | Specification |
|---|---|
| **Purpose** | Partner store operations hub (Multi Vendor) |
| **Platform** | Web responsive (desktop-first) |

```
┌─────────────────────────────────────────────────────┐
│ 🏪 اسم المتجر                    🔔 👤 أحمد        │  ← Header
├──────────┬──────────────────────────────────────────┤
│ [📊]     │ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐   │
│ لوحة التحكم│ │طلبات │ │إيرادات│ │عملاء │ │معلقة │   │  ← KPI cards row
│           │ │ ٤٥   │ │١٢٠٠ج │ │نشط   │ │ ٣   │   │
│ [📋]     │ └──────┘ └──────┘ └──────┘ └──────┘   │
│ الطلبات   │                                       │
│           │  أحدث الطلبات:                        │  ← Recent orders table
│ [📦]     │ ┌──────┬──────┬──────┬──────┬──────┐   │
│ المنتجات  │ │رقم   │عميل  │المبلغ│الحالة│إجراء │   │
│           │ │SE-123│محمد  │٨٥ ج  │جديد   │[قبول]│   │
│ [📋]     │ │...   │...   │...   │...   │...   │   │
│ المخزون   │ └──────┴──────┴──────┴──────┴──────┘   │
│           │                                       │
│ [👥]     │  تنبيهات المخزون المنخفض:               │  ← Low stock alerts
│ العملاء   │  🥕 جزر - ٢ كجم متبقي                  │
│           │  🍅 طماطم - ٥ كجم متبقي               │
│ [🏷️]     │                                       │
│ الخصومات  │  الإيرادات (آخر ٧ أيام):              │  ← Revenue chart
│           │  ┌─────────────────────────────┐      │
│ [📊]     │  │  📈 Line chart             │      │
│ التقارير  │  └─────────────────────────────┘      │
│           │                                       │
│ [📈]     │                                       │
│ التحليلات │                                       │
│           │                                       │
│ [👤]     │                                       │
│ الموظفون  │                                       │
│           │                                       │
│ [⚙️]     │                                       │
│ الإعدادات │                                       │
└──────────┴──────────────────────────────────────────┘
```

**Sidebar navigation:**

| Icon | Label (AR) | Label (EN) |
|---|---|---|
| 📊 | لوحة التحكم | Dashboard |
| 📋 | الطلبات | Orders |
| 📦 | المنتجات | Products |
| 📋 | المخزون | Inventory |
| 👥 | العملاء | Customers |
| 🏷️ | الخصومات | Discounts |
| 📊 | التقارير | Reports |
| 📈 | التحليلات | Analytics |
| 👤 | الموظفين | Employees |
| ⚙️ | الإعدادات | Settings |

---

### Product Management

```
┌─────────────────────────────────────────────────────┐
│ 📦 المنتجات                       [+ إضافة منتج]   │  ← Header + CTA
├──────────┬──────────────────────────────────────────┤
│ Sidebar  │ ┌──────────────────────────────────────┐ │
│          │ │ 🔍 بحث │ [الكل ▼] │ [نشط ▼] │ [...] │ │  ← Filters + search
│          │ ├────────────────────────────────────────┤│
│          │ │ ☐ │ الصورة │ الاسم │ SKU │ القسم     ││  ← Table header
│          │ │ ☐ │ 🖼️ │ طماطم│TOM001│خضروات│...   ││
│          │ │ ☐ │ 🖼️ │ خيار │CUC001│خضروات│...   ││
│          │ │ ☐ │ 🖼️ │ تفاح │APP001│فواكه│...   ││
│          │ │ ...│ ...  │ ...  │ ... │ ... │...   ││
│          │ └────────────────────────────────────────┘│
│          │                                          │
│          │ إجراءات مجمعة: [تفعيل] [تعطيل] [حذف]    │  ← Bulk actions
└──────────┴──────────────────────────────────────────┘
```

| Column | Detail |
|---|---|
| ☐ | Checkbox for bulk selection |
| Image | Product thumbnail (60×60px) |
| Name | Arabic product name |
| SKU | Stock keeping unit code |
| Category | Department/category tag |
| Price | Current selling price |
| Stock | Quantity in stock |
| Status | مفعل / معطل (Active/Disabled) toggle |
| Actions | Edit, Duplicate, Delete icons |

**Add/Edit Product modal:**
- Product images (upload multiple, drag to reorder)
- Name (AR) + Name (EN)
- Description (AR)
- Category dropdown
- Unit type (كجم, جرام, لتر, قطعة)
- Price
- Compare price (for strikethrough)
- Stock quantity
- SKU (auto-generated or manual)
- Status toggle

---

### Orders Management

```
┌─────────────────────────────────────────────────────┐
│ 📋 الطلبات                                          │
├──────────┬──────────────────────────────────────────┤
│ Sidebar  │ [الكل] [جديد] [مؤكد] [قيد التحضير]     │  ← Status filter tabs
│          │ [جاهز] [تم الاستلام]                     │
│          │                                          │
│          │ ┌──────┬──────┬──────┬──────┬──────┬────┐│
│          │ │رقم   │عميل  │المبلغ│الحالة│الوقت │إجراء││  ← Orders table
│          │ │SE-123│محمد  │٨٥ ج  │جديد  │١٠:٣٠│[قبول]││
│          │ │SE-122│أحمد  │١٢٠ ج │تحضير │١٠:٢٠│[جهز] ││
│          │ │SE-121│سارة  │٦٠ ج  │جاهز  │٠٩:٥٠│─    ││
│          │ │...   │...   │...   │...   │...  │...  ││
│          │ └──────┴──────┴──────┴──────┴──────┴────┘│
│          │                                          │
│          │ (Click row → Slide-out detail panel)     │
└──────────┴──────────────────────────────────────────┘
```

**Order detail panel (slide-out):**

```
┌──────────────────────────────┐
│ [✕]  تفاصيل الطلب #SE-123   │
│                              │
│  👤 محمد أحمد                │
│  📞 ٠١٠XXX                  │
│  📍 ١٥ شارع الجمهورية       │
│                              │
│  المنتجات:                   │
│  🥕 جزر × ٢ = ٣٠ ج          │
│  🍅 طماطم × ١ = ٢٥ ج       │
│  🧅 بصل × ٢ = ٣٠ ج         │
│  ─────────────               │
│  الإجمالي: ٨٥ ج.م           │
│                              │
│  💵 الدفع: عند الاستلام      │
│  🕐 الطلب: ١٠:٣٠ ص          │
│                              │
│  ⏱ الوقت المنقضي: ١٢ د      │
│                              │
│  ┌──────────────────────┐    │
│  │ [قبول] [تحضير] [جاهز]│    │  ← Status action buttons
│  └──────────────────────┘    │
└──────────────────────────────┘
```

| Status action flow | |
|---|---|
| جديد (New) | → [قبول] (Accept) → مؤكد |
| مؤكد (Confirmed) | → [بدء التحضير] → قيد التحضير |
| قيد التحضير (Preparing) | → [تجهيز] → جاهز |
| جاهز (Ready) | → (Awaiting driver pickup) |
| تم الاستلام (Picked up) | → (Completed, no action needed) |

---

### Inventory & Settings (Additional Screens)

**Inventory screen:** Stock level table with low-stock highlighting, batch update, inventory alerts configuration.

**Settings screen:** Store info, delivery zones, delivery fee, minimum order, working hours, days off, notification preferences.

---

## Admin Dashboard Wireframes

### Admin Dashboard Home

| Property | Specification |
|---|---|
| **Purpose** | Platform-wide administration and monitoring |
| **Platform** | Web responsive (desktop-first) |

```
┌─────────────────────────────────────────────────────────┐
│ 🏪 شبرا إكسبرس              🔍 [بحث] 🔔 🧑 المسؤول    │  ← Header
├──────────┬──────────────────────────────────────────────┤
│ [📊]     │  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐       │
│ Dashboard│  │طلبات │ │متاجر │ │مندوبين│ │إيرادات│       │  ← KPI cards
│          │  │١,٢٥٠ │ │نشطة  │ │نشط   │ │اليوم  │       │
│ [📈]     │  │      │ │ ٤٨  │ │ ٣٢   │ │٤٥,٠٠٠ج│       │
│ Analytics│  └──────┘ └──────┘ └──────┘ └──────┘       │
│          │                                             │
│ [🏪]     │  إجراءات سريعة:                              │  ← Quick actions row
│ المتاجر  │  ┌─────────────────┐ ┌──────────────────┐   │
│          │  │🆕 متاجر معلقة ٣│ │🪪 مستندات معلقة ٥│   │
│ [👥]     │  └─────────────────┘ └──────────────────┘   │
│ المستخدمين│  ┌─────────────────┐ ┌──────────────────┐   │
│          │  │💰 عمولات معلقة   │ │🎫 تذاكر الدعم ٢   │   │
│ [🛵]     │  └─────────────────┘ └──────────────────┘   │
│ المندوبين│                                             │
│          │  ┌─────────────────────────────────────────┐ │
│ [📋]     │  │  📈 الطلبات (آخر ٧ أيام)               │ │  ← Line chart
│ الطلبات  │  └─────────────────────────────────────────┘ │
│          │                                             │
│ [💳]     │  ┌────────────┐ ┌────────────────────────┐  │
│ المدفوعات│  │  🥧 الإيرادات│ │ 📊 أفضل المتاجر       │  │  ← Charts row
│          │  │  (Pie chart) │ │ (Bar chart)           │  │
│ [💰]     │  └────────────┘ └────────────────────────┘  │
│ المحافظ  │                                             │
│          │  النشاط الأخير:                              │  ← Activity feed
│ [💼]     │  🛵 تم توصيل طلب #SE-123                    │
│ العمولات │  🏪 متجر جديد: الخضروات الطازجة             │
│          │  💬 تذكرة دعم جديدة من محمد                  │
│ [🎟️]    │                                             │
│ الكوبونات│  🏷️ [متجر واحد] [متعدد المتاجر]            │  ← Mode badge + switch
│          │                                             │
│ [📝]     │                                             │
│ المحتوى  │                                             │
│          │                                             │
│ [⚙️]     │                                             │
│ الإعدادات│                                             │
└──────────┴──────────────────────────────────────────────┘
```

**Mode badge:**
- Shows current mode: "🛒 وضع المتجر الواحد" or "🏪 وضع المتاجر المتعددة"
- Switch button with confirmation dialog

---

### Store Management

```
┌─────────────────────────────────────────────────────┐
│ 🏪 إدارة المتاجر                  [+ إضافة متجر]    │
├──────────┬──────────────────────────────────────────┤
│ Sidebar  │ ┌──────────────────────────────────────┐ │
│          │ │ 🔍 بحث │ [الكل ▼] │ [نشط ▼] │ [...] │ │
│          │ ├────────────────────────────────────────┤│
│          │ │المتجر│المالك│الفئة│الحالة│الطلبات│الإيرادات││
│          │ │الخضروات│محمد │طعام │🟢نشط │ ١٢٠٠ │٤٥٠٠٠ج││
│          │ │الفواكه│سارة │طعام │🟡معلق │─    │─    ││
│          │ │المخبوزات│خالد │مخبوزات│🔴موقوف│ ٤٠٠│١٢٠٠٠ج││
│          │ │...    │...  │...  │...   │...  │...  ││
│          │ └────────────────────────────────────────┘│
│          │                                          │
│          │ الإجراءات: [اعتماد] [تعليق] [حذف]       │
└──────────┴──────────────────────────────────────────┘
```

**Store detail view:**
- Store info: Name, logo, cover, description, contact
- Owner info: Name, phone, email
- Performance: Orders count, revenue, rating, cancellation rate
- Commission: Current rate, override option
- Product catalog: Quick view of store's products
- Order history: Recent orders from this store
- Status actions: Activate, Suspend, Approve, Reject

**Moderation flow:**
- New store application → Review details → Approve (with welcome message) or Reject (with reason)

---

### User & Driver Management

```
┌─────────────────────────────────────────────────────┐
│ 👤 إدارة المستخدمين                                  │
├──────────┬──────────────────────────────────────────┤
│ Sidebar  │ [المستخدمين] [المندوبين]                  │  ← Tabs
│          │                                          │
│          │ ┌──────┬──────┬──────┬──────┬──────┬────┐│
│          │ │الاسم │الهاتف│البريد│الطلبات│التاريخ│الحالة││
│          │ │محمد  │٠١٠..│m@...│ ٤٥  │١/٢٢│🟢نشط ││
│          │ │أحمد  │٠١٢..│a@...│ ١٢  │٣/٢٢│🟡معلق ││
│          │ │...   │...  │...  │...  │...  │...  ││
│          │ └──────┴──────┴──────┴──────┴──────┴────┘│
│          │                                          │
│  ═══════════════════════════════════════════════════ │
│          │                                          │
│          │ ┌──────┬──────┬──────┬──────┬──────┬────┐│
│          │ │المندوب│الهاتف│المركبة│الحالة│التقييم│المستندات││
│          │ │خالد  │٠١٠..│سيارة │🟢متصل│٤.٨  │✅✅✅ ││
│          │ │علي   │٠١٢..│موتوسيكل│🟡معلق│─    │❌✅✅││
│          │ └──────┴──────┴──────┴──────┴──────┴────┘│
└──────────┴──────────────────────────────────────────┘
```

**Document verification panel:**
- Document type: ID (بطاقة), Driving license (رخصة قيادة), Vehicle registration (رخصة مركبة)
- Preview uploaded images
- Approve / Reject buttons with notes field

---

### Feature Flags & Mode Switching

```
┌─────────────────────────────────────────────────────┐
│ ⚙️ إعدادات المنصة  →  الميزات                        │
├──────────┬──────────────────────────────────────────┤
│ Sidebar  │  الميزات:                                │
│          │                                         │
│          │  ┌─────────────────────────────────────┐ │
│          │  │ وضع المتجر الواحد          🟢 مفعل │ │
│          │  │ وضع المتاجر المتعددة       🔴 معطل │ │
│          │  │ المحفظة                    🟢 مفعل │ │
│          │  │ برنامج الإحالة             🟢 مفعل │ │
│          │  │ نقاط الولاء                🔴 معطل │ │
│          │  │ الدفع الإلكتروني           🟢 مفعل │ │
│          │  │ الدفع عند الاستلام         🟢 مفعل │ │
│          │  │ التوصيل الفوري (ASAP)      🟢 مفعل │ │
│          │  └─────────────────────────────────────┘ │
│          │                                         │
│          │  ┌─────────────────────────────────────┐ │
│          │  │ تبديل وضع المنصة                    │ │
│          │  │                                     │ │
│          │  │  [وضع المتجر الواحد]                │ │
│          │  │  [وضع المتاجر المتعددة]             │ │
│          │  │                                     │ │
│          │  │  التنبيه: الطلبات قيد التنفيذ ستستمر│ │
│          │  │  الطلبات الجديدة ستستخدم الوضع الجديد│ │
│          │  │                                     │ │
│          │  │  [تأكيد التبديل]  [إلغاء]           │ │
│          │  └─────────────────────────────────────┘ │
└──────────┴──────────────────────────────────────────┘
```

**Mode switch confirmation dialog:**
- Explains impact: "الطلبات قيد التنفيذ ستستمر. الطلبات الجديدة ستستخدم الوضع الجديد"
- Confirm / Cancel buttons

---

### Additional Admin Screens

**Payments & Wallets:** Transaction log, wallet balances, manual adjustments, payout management.

**Commission Management:** Per-store commission rates, tiered commission rules, commission earning reports.

**Coupons & Promotions:** Create/edit discount codes, usage limits, expiry dates, applicable stores/categories.

**Content Management:** Banner images, notification templates, app messages, About/FAQ content.

**Analytics & Reports:** Order volume trends, revenue analytics, customer acquisition, driver performance, store performance, exportable reports.

---

## Mode Variations Summary

| Screen | Single Store Mode | Multi Vendor Mode |
|---|---|---|
| **Home — Zone 6** | "الأكثر طلباً" (Most Requested) — product row | "المتاجر المميزة" (Featured Stores) — store cards row |
| **Home — Zone 8** | "تسوق حسب القسم" (Shop by Department) — category grid | "متاجر قريبة" (Nearby Stores) — vertical store list |
| **Search** | Search single catalog — results are products only | Search across stores + products — results include store attribution |
| **Stores Tab** | Hidden (not shown in bottom nav) | Visible as 3rd or 5th tab, shows all partner stores |
| **Store Details** | Not a standalone screen; store = the app itself | Partner store pages with store branding |
| **Cart** | Single store cart — one subtotal, one delivery fee | Grouped by store — per-store subtotals, fees, minimum warnings |
| **Checkout** | Single checkout, one delivery fee | Per-store delivery fees, consolidated or split checkout |
| **Order Tracking** | Direct store → customer | Store → driver → customer (marketplace flow) |
| **Store Dashboard** | Not used (admin manages centrally via Single Store admin) | Partner store owners manage their own catalog, orders, inventory |
| **Admin — Mode Badge** | Shows "وضع المتجر الواحد" — manages one inventory | Shows "وضع المتاجر المتعددة" — manages stores, commissions, vendor approval |

---

## States Documentation

### Universal States Matrix

Every screen in the application must handle the following states:

| State | Description | Visual Treatment | User Action |
|---|---|---|---|
| **Default/Populated** | Normal content display | Standard layout with data | Normal interaction |
| **Loading** | Content is being fetched | Skeleton screens (shimmer animation) per content zone | No action needed; auto-resolves |
| **Refresh** | Pull-to-refresh or manual reload | Spinner at top, content remains visible | Pull down or tap refresh |
| **Empty** | No data to display | Contextual illustration + message + CTA button (e.g., "ابدأ التسوق") | Tap CTA to navigate |
| **Error** | Failed to load data | Friendly error message + illustration + "إعادة المحاولة" button | Tap retry |
| **Offline** | No internet connection | Top banner "أنت غير متصل بالإنترنت" — cached content shown below | Wait for connection or browse cached data |
| **Partial** | Some content loaded, some failed | Mixed state — loaded zones visible, failed zones show error inline | Per-zone retry |
| **Edge — End of list** | No more items to load | "لقد وصلت إلى النهاية" or "لا توجد نتائج أكثر" message | No action |
| **Edge — Rate limited** | Too many requests | Toast "طلبات كثيرة جداً، حاول لاحقاً" | Wait and retry |
| **Edge — Session expired** | Auth token expired | Redirect to Login with message "انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى" | Re-login |

### Per-Screen State Map

| Screen | Loading | Empty | Error | Offline | Edge Cases |
|---|---|---|---|---|---|
| **Splash** | Init spinner | N/A | Config fetch retry | N/A | Stuck on splash (timeout → error) |
| **Onboarding** | N/A | N/A | N/A | N/A | N/A |
| **Login** | Button spinner | N/A | Field errors, auth fail | Banner + disabled | Too many attempts → lockout |
| **OTP** | Verifying spinner | N/A | Invalid code | Banner + disabled | Max attempts → new code required |
| **Register** | Button spinner | N/A | Field errors | Banner + disabled | Phone already registered |
| **Location** | Map placeholder | No recent addresses | Geocode fail | Banner + retry | GPS denied → manual only |
| **Home** | Shimmer per zone | First visit prompt | Per-zone toast retry | Cache + banner | N/A |
| **Stores (MV)** | Skeleton cards | "لا توجد متاجر" | Retry | Banner + cache | No stores in area |
| **Store Details** | Skeleton header+grid | Empty category | Retry | Banner + cache | Out-of-stock products |
| **Product Details** | Skeleton layout | N/A | Retry | Cached data | Out of stock, max qty |
| **Search** | Skeleton grid | "لا توجد نتائج" + suggestions | Retry | Banner | No recent/trending (first visit) |
| **Cart** | Spinner overlay | "سلتك فارغة" + CTA | Sync error | Checkout disabled | Max items, below minimum |
| **Checkout** | Step spinner | No saved addresses | Payment fail | Banner | No time slots available |
| **Order Confirmation** | Placing spinner | N/A | Placement fail → back to checkout | N/A | N/A |
| **Order Tracking** | Map placeholder | N/A | Map fail → text fallback | Banner | Cancelled order, driver cancelled |
| **Profile** | Skeleton layout | N/A | Load fail → retry | Cache | N/A |
| **Orders List** | Skeleton cards | "لا توجد طلبات" + CTA | Retry | Cache | End of list |
| **Favorites** | Skeleton grid | "لا توجد مفضلات" + CTA | Retry | Cache | N/A |
| **Notifications** | Skeleton list | "لا توجد إشعارات" | Retry | Cache | N/A |
| **Driver Dashboard** | Skeleton stats | First-time prompt | Retry | Offline toggle disabled | N/A |
| **Incoming Order** | N/A | N/A | N/A | N/A | Timer expires |
| **Driver Order Details** | Spinner | N/A | Action fail → retry | Banner | COD mismatch |
| **Driver Earnings** | Skeleton numbers | New driver message | Retry | Cache | Pending payouts |
| **Store Dashboard** | Skeleton KPIs | First-time setup prompt | Retry | N/A | N/A |
| **Product Mgmt** | Table skeleton | "لا توجد منتجات" + Add CTA | Retry | N/A | Duplicate SKU |
| **Orders Mgmt** | Table skeleton | "لا توجد طلبات" | Retry | N/A | Invalid status transition |
| **Admin Dashboard** | Skeleton KPIs | N/A | Retry | N/A | N/A |
| **Store Mgmt** | Table skeleton | "لا توجد متاجر" | Retry | N/A | N/A |
| **User/Driver Mgmt** | Table skeleton | "لا يوجد مستخدمين" | Retry | N/A | N/A |
| **Feature Flags** | Spinner | N/A | Save fail → retry | N/A | Mode switch with active orders |

### General Offline Behavior

1. **Banner**: Non-dismissable top banner "أنت غير متصل بالإنترنت — يتم عرض بيانات مخزنة"
2. **Cached data**: Previously loaded content shown where available
3. **Write operations disabled**: Add to cart, checkout, login, register disabled
4. **Read operations**: Browsing cached content allowed
5. **Reconnection**: Auto-detect, banner dismissed, fresh data loaded
6. **Cache strategy**: LRU cache, 100 most recent products/orders, 50 recent searches

---

## Deliverables & Checklist

### Deliverables for Phase 4

- [x] Customer App Wireframe Specs (18 key screens)
  - Splash, Onboarding, Login, OTP, Register, Location Selection, Home, Stores (MV), Store Details, Product Details, Search, Cart, Checkout (4 steps), Order Confirmation, Live Tracking, Profile, Orders List, Favorites, Notifications
- [x] Driver App Wireframe Specs (6 key screens)
  - Dashboard, Incoming Order, Order Details & Navigation, Earnings, Orders List, Profile
- [x] Store Dashboard Wireframe Specs (4 key screens)
  - Dashboard Home, Product Management, Orders Management, Inventory & Settings
- [x] Admin Dashboard Wireframe Specs (5 key screens)
  - Dashboard Home, Store Management, User/Driver Management, Feature Flags & Mode Switching, Additional Screens (Payments, Commissions, Coupons, CMS, Analytics)
- [x] Mode Variations Table (Single Store vs Multi Vendor — 10 dimensions)
- [x] States Documentation (Universal matrix + Per-screen map + Offline behavior)

### Review Checklist

- [ ] Every screen has clear layout zone descriptions
- [ ] Screens cover all 4 platforms (Customer, Driver, Store Owner, Admin)
- [ ] Single Store and Multi Vendor variations documented
- [ ] States (loading, empty, error, edge) defined for each screen
- [ ] Arabic/RTL layout considerations included
- [ ] Navigation between screens is clear
- [ ] All customer screens from brief are referenced
- [ ] Driver order flow follows: Accept → Navigate → Arrive → Pickup → Deliver → Complete
- [ ] Admin mode switch includes confirmation dialog with impact explanation
- [ ] Offline behavior is consistent across all screens
