# Phase 6: High Fidelity Screens — Visual Specifications

> **Project**: Shubra Express — Arabic-first grocery delivery platform
> **Design System**: Material Design 3
> **Language**: Arabic (RTL)
> **Version**: 1.0

---

## Brand Palette

| Token | Value | Usage |
|-------|-------|-------|
| `--color-primary` | `#0F766E` | Headers, buttons, links, active states |
| `--color-secondary` | `#10B981` | Secondary actions, accents |
| `--color-accent` | `#F97316` | Promotions, badges, ratings, highlights |
| `--color-background` | `#F8FAFC` | Screen backgrounds |
| `--color-surface` | `#FFFFFF` | Cards, sheets, dialogs |
| `--color-text-primary` | `#111827` | Headlines, body text |
| `--color-text-secondary` | `#6B7280` | Labels, captions, hints |
| `--color-text-disabled` | `#9CA3AF` | Disabled text, strikethrough |
| `--color-success` | `#22C55E` | Confirmations, online status |
| `--color-warning` | `#F59E0B` | Alerts, low stock |
| `--color-error` | `#EF4444` | Errors, delete actions |
| `--color-primary-container` | `#CCFBF1` | Chip active bg, light teal |
| `--color-surface-variant` | `#F1F5F9` | Inactive chip bg, dividers |

---

## CUSTOMER APP

---

### Screen: Home (Default — Logged In)

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Status Bar** | System default — transparent background overlaid on header | 24px |
| **2. Header Bar** | `--color-primary` (#0F766E) background. Right-aligned (RTL): Address selector with chevron `توصيل إلى: شبرا الخيمة، المطرية` in white. Left-aligned: Notification bell icon with red unread badge. All text white. | 56px |
| **3. Search Bar** | White surface (`--color-surface`), `--radius-full`, elevation 1dp. Right-aligned search icon + placeholder `ابحث عن منتج...`. 8px gap below header. | 48px |
| **4. Promo Carousel** | Full-width, 2:1 aspect ratio. 3 swipeable slides with dot indicators. Each slide: gradient background (primary→secondary or accent→warning), white text headline + subtitle + `تسوق الآن` CTA button. | 200px |
| **5. Quick Category Chips** | Horizontal scrollable row. Each: 60×60px circle icon + 12px Arabic label below. Active = `--color-primary-container` bg, inactive = `--color-surface-variant` bg. Categories: خضروات, ألبان, مخبوزات, لحوم, مشروبات, مقرمشات, مجمدات, تنظيف. | 90px |
| **6. Best Offers Section** | Section header `أفضل العروض` + `عرض الكل` link. Horizontal scroll row. Cards: 140×200px, `--color-surface`, 8px radius, 1dp elevation. Image top 60%, name (13px bold), price (14px bold `--color-primary`), original price strikethrough, discount badge `--color-accent`. | 260px |
| **7. Content Grid** | **Multi Vendor**: `متاجر قريبة` — horizontal store cards (logo, name, rating ⭐, delivery time). **Single Store**: `تسوق حسب الفئة` — 2-column category grid with illustration + label. See mode variations below. | Variable |
| **8. Bottom Tab Bar** | 5 tabs with icons + labels. Active: `--color-primary` icon+label. Inactive: `--color-text-secondary`. Tabs: الرئيسية, التصنيفات, السلة, المفضلة, حسابي. | 64px |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `AppBar` | Header bar (56px, primary) |
| `SearchBar` | Search input (48px, full-width, rounded) |
| `Carousel` | Promo banner (2:1, autoplay, dot indicators) |
| `Chip` | Category chips (circular, icon+label) |
| `ProductCardHorizontal` | Best offers scroll row |
| `SectionHeader` | "أفضل العروض" + "عرض الكل" link |
| `StoreCard` (Multi Vendor) | Store horizontal cards |
| `CategoryGrid` (Single Store) | 2-column category grid |
| `BottomNavigation` | 5-tab bottom bar |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Address | `Body Medium` | `توصيل إلى: شبرا الخيمة، المطرية` | 14px Regular |
| Search placeholder | `Body Medium` | `ابحث عن منتج...` | 14px Regular |
| Slide headline | `Headline Small` | `توصيل مجاني للطلبات فوق ١٠٠ ج.م` | 24px Bold |
| Slide subtitle | `Body Large` | `لفترة محدودة` | 16px Regular |
| Slide CTA | `Label Large` | `تسوق الآن` | 14px Medium |
| Category label | `Caption` | `خضروات` | 12px Regular |
| Section title | `Title Medium` | `أفضل العروض` | 16px Medium |
| See all link | `Label Large` | `عرض الكل` | 14px Medium |
| Product name | `Label Medium` | `تفاح أحمر` | 13px Bold |
| Product price | `Title Small` | `٣٥ ج.م` | 14px Bold |
| Original price | `Caption` | `٤٠ ج.م` | 12px Strikethrough |
| Discount badge | `Label Small` | `٢٠٪` | 11px Bold |
| Tab label | `Label Medium` | `الرئيسية` | 12px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Header bg | `--color-primary` | #0F766E |
| Header text | `--color-on-primary` | #FFFFFF |
| Search bg | `--color-surface` | #FFFFFF |
| Search elevation | `--elevation-1` | Box-shadow 0 1px 3px |
| Slide gradient | Primary→Secondary | #0F766E → #10B981 |
| Slide accent | Accent→Warning | #F97316 → #F59E0B |
| Active chip | `--color-primary-container` | #CCFBF1 |
| Inactive chip | `--color-surface-variant` | #F1F5F9 |
| Product price | `--color-primary` | #0F766E |
| Discount badge | `--color-accent` | #F97316 |
| Active tab | `--color-primary` | #0F766E |
| Inactive tab | `--color-text-secondary` | #6B7280 |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton rectangles for carousel (3 blocks), chips row (6 circles), product cards (4 rectangles) |
| **Empty (first visit)** | Onboarding card: `مرحباً بك في شبرا إكسبرس! ابدأ بتحديد عنوانك` with `تحديد العنوان` CTA |
| **Populated** | Full content as described above |
| **Error** | Snackbar: `تعذر تحميل المنتجات. اسحب للتحديث.` + pull-to-refresh enabled |

#### RTL Specifics

- Address chevron appears **before** text (left side in RTL = leading)
- Search icon on **right** side of input
- Section header "أفضل العروض" right-aligned, "عرض الكل" left-aligned
- Product card content flows right→left (image right, text left)
- Bottom tab order: rightmost = first tab (الرئيسية)
- Scroll direction for horizontal rows: swipe left = move right (content starts from right edge)

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Section 6 | `المنتجات الأكثر مبيعاً` (Best Selling) | `منتجات من متاجرك المفضلة` (From fave stores) |
| Section 7 | `تسوق حسب الفئة` — 2-column category grid | `متاجر قريبة` — horizontal store cards |
| Store card tap | N/A (single store) | Navigates to Store Detail screen |
| Category tap | Filters products in current store | Filters across all stores |

---

### Screen: Product Details

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Top Bar** | Transparent overlay on image. Right: `رجوع` back arrow. Left: Share icon. | 56px |
| **2. Image Gallery** | Full-width 1:1 ratio image, swipeable for multiple images, pinch-to-zoom. Dot indicators. | Width = Height |
| **3. Product Info** | 16px horizontal padding. Name (Headline Small 24px bold), description (Body Medium 14px `--color-text-secondary`), rating (star icon `--color-accent` + `٤.٨ (٢٣٥ تقييم)` Body Medium), price (Title Large 22px bold `--color-primary` + `ج.م.` + original price Body Small 12px strikethrough if on sale). | ~140px |
| **4. Variation Selector** | Label `اختر الحجم` then chip row: ١كجم, ٥٠٠جم, ٢٥٠جم. Active chip `--color-primary-container`. | 64px |
| **5. Quantity Selector** | `- 1 +` inline row, 40px height, border outline, `--color-primary` for ± icons. | 48px |
| **6. Product Details** | Collapsible `تفاصيل المنتج`. Expandable text: origin, brand, storage instructions. | Variable |
| **7. Nutrition Info** | Collapsible `المعلومات الغذائية` (when applicable). | Variable |
| **8. Related Products** | Section header `منتجات مشابهة` + horizontal scroll row (same card style as Home). | ~200px |
| **9. Add to Cart Bar** | Fixed bottom. Total price right-aligned. `أضف إلى السلة` button full-width, `--color-primary`, 48px height, 16px radius, white text. | 64px |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `AppBar` | Transparent back+share overlay |
| `ImageGallery` | 1:1 swipeable gallery with dots |
| `Rating` | Star icon + numeric + count |
| `PriceDisplay` | Current price + original strikethrough |
| `Chip (selection)` | Variation chips (1kg / 500g / 250g) |
| `QuantitySelector` | - / count / + inline |
| `CollapsibleSection` | Product details, nutrition |
| `ProductCardHorizontal` | Related products row |
| `BottomBar` | Fixed add-to-cart bar |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Back | `Label Large` | `رجوع` | 14px Medium |
| Product name | `Headline Small` | `تفاح أحمر بلدي` | 24px Bold |
| Description | `Body Medium` | `تفاح طازج مستورد من لبنان` | 14px Regular |
| Rating | `Body Medium` | `٤.٨ (٢٣٥ تقييم)` | 14px Regular |
| Current price | `Title Large` | `٣٥ ج.م` | 22px Bold |
| Original price | `Body Small` | `٤٠ ج.م` | 12px Strikethrough |
| Variation label | `Label Large` | `اختر الحجم` | 14px Medium |
| Variation chip | `Label Medium` | `١ كجم` | 12px Medium |
| Quantity | `Title Medium` | `١` | 16px Medium |
| Collapsible title | `Title Small` | `تفاصيل المنتج` | 14px Medium |
| Section title | `Title Medium` | `منتجات مشابهة` | 16px Medium |
| Add to cart | `Label Large` | `أضف إلى السلة` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Top bar icons | `--color-on-surface` | #111827 |
| Star rating | `--color-accent` | #F97316 |
| Current price | `--color-primary` | #0F766E |
| Strikethrough | `--color-text-disabled` | #9CA3AF |
| Active variation chip | `--color-primary-container` | #CCFBF1 |
| Quantity border | `--color-outline` | #D1D5DB |
| ± icons | `--color-primary` | #0F766E |
| Add to cart btn | `--color-primary` | #0F766E |
| Add to cart text | `--color-on-primary` | #FFFFFF |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton for image (square block) + 3 text lines + button |
| **Out of stock** | `نفد من المخزون` overlay on image (semi-transparent black + white text). Button changes to `أخبرني عند التوفر` outlined. |
| **Added to cart** | Button text morphs to `تمت الإضافة ✓` for 2s, then reverts. Cart badge in tab bar increments. |
| **Error** | Snackbar `تعذر تحميل تفاصيل المنتج` with retry |

#### RTL Specifics

- Back arrow points **right** (leading edge in RTL)
- Share icon on **left** side (trailing edge)
- Price text `٣٥ ج.م` reads right→left naturally
- Quantity selector: `-` on right, `+` on left
- Related products scroll starts from right edge

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Related products | From same store | From multiple stores |
| "منتجات مشابهة" source | Store's catalog | Cross-store similar items |

---

### Screen: Cart

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Header Bar** | `سلة التسوق` title + item count `٣ عناصر` | 56px |
| **2. Items List** | Scrollable. Each item card 72px: thumbnail 56×56px (8px radius), name (14px), unit (12px `--color-text-secondary`), price (14px bold right-aligned), compact quantity selector (32px -/+) below name. Swipe left to delete with confirmation dialog. | Variable |
| **3. Store Groupers** | **Multi Vendor only**: Items grouped by store with store name header row + separator | Variable |
| **4. Promo Code** | Inline input + `تطبيق` button. Applied coupon shown as chip with ❌ remove. | 56px |
| **5. Order Summary** | Subtotal `المجموع الفرعي`, delivery fee `رسوم التوصيل`, discount `الخصم` (`--color-success`), total `الإجمالي` (`--color-primary` bold). | ~120px |
| **6. Checkout Bar** | Fixed bottom. `متابعة` full-width `--color-primary`. Disabled if below minimum (shows `أضف ٢٥ ج.م. أخرى للطلب`). | 64px |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `AppBar` | Header with title + count |
| `CartItem` | 72px horizontal card with thumb, info, qty |
| `QuantitySelectorCompact` | Small 32px -/+ inline |
| `StoreGroupHeader` (MV) | Store name separator |
| `Chip` | Applied promo code chip |
| `PriceSummary` | Subtotal, fee, discount, total |
| `BottomBar` | Checkout CTA |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Title | `Title Large` | `سلة التسوق` | 22px Bold |
| Item count | `Body Medium` | `٣ عناصر` | 14px Regular |
| Item name | `Body Large` | `تفاح أحمر` | 14px Regular |
| Item unit | `Body Small` | `١ كجم` | 12px Regular |
| Item price | `Title Small` | `٣٥ ج.م` | 14px Bold |
| Subtotal | `Body Large` | `المجموع الفرعي` | 14px Regular |
| Total | `Title Medium` | `الإجمالي` | 16px Bold |
| Total value | `Title Medium` | `١٢٠ ج.م` | 16px Bold |
| Checkout | `Label Large` | `متابعة` | 14px Medium |
| Min order note | `Body Small` | `أضف ٢٥ ج.م. أخرى للطلب` | 12px Regular |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Discount value | `--color-success` | #22C55E |
| Total value | `--color-primary` | #0F766E |
| Checkout btn | `--color-primary` | #0F766E |
| Checkout disabled | `--color-surface-variant` | #F1F5F9 |
| Remove chip ❌ | `--color-error` | #EF4444 |
| Swipe delete bg | `--color-error` | #EF4444 |
| Unit text | `--color-text-secondary` | #6B7280 |

#### States

| State | Behaviour |
|-------|-----------|
| **Empty** | Illustration + `سلة التسوق فارغة` headline + `تصفح المنتجات` CTA button |
| **Loading** | Spinner overlay + skeleton item cards |
| **Populated** | Full items list + summary + checkout |
| **Below minimum** | Checkout button disabled, warning text `أضف ٢٥ ج.م. أخرى للطلب` |
| **Swipe delete** | Red background revealed, confirmation dialog `هل تريد حذف هذا المنتج؟` |
| **Promo applied** | Coupon chip shown, discount line appears in summary |

#### RTL Specifics

- Price aligned to **left** (trailing edge in RTL, since that's where numbers naturally sit)
- Quantity selector: `-` on right, `+` on left
- Swipe left = reveal delete (same direction as LTR)
- Summary labels right-aligned, values left-aligned

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Store headers | None | Each store section has store name + logo |
| Delivery fee | Single fee | Per-store delivery fee |
| Minimum order | Single minimum | Per-store minimum, individual warnings |
| Subtotal | Single line | Per-store subtotal + combined total |
| Checkout | Single flow | Flow per-store or combined (configurable) |

---

### Screen: Checkout (4-Step Flow)

#### Step 1 — Address

| Zone | Description |
|------|-------------|
| **Header** | `تأكيد العنوان` with back arrow |
| **Saved Addresses** | Selectable cards with radio button. Each: label (المنزل/العمل), address text, edit button |
| **Add New** | Outline button `+ إضافة عنوان جديد` |
| **Address Form** | Dropdown (المنزل، العمل، أخرى), inputs: المنطقة, الشارع, المبنى, الدور, الشقة, معلم قريب (optional). Map pin confirmation. |
| **Delivery Instructions** | Optional textarea `تعليمات التوصيل` |
| **Continue** | `التالي` full-width `--color-primary` |

#### Step 2 — Delivery Time

| Zone | Description |
|------|-------------|
| **Header** | `وقت التوصيل` |
| **Date Pills** | Chip selector: اليوم, غداً, بعد غد |
| **ASAP Option** | `أسرع وقت` highlighted chip |
| **Time Slots** | Vertical radio list: ٩-١٠ ص, ١٠-١١ ص, etc. |
| **Continue** | `التالي` |

#### Step 3 — Payment

| Zone | Description |
|------|-------------|
| **Header** | `طريقة الدفع` |
| **Payment Methods** | Radio cards with icon: الدفع عند الاستلام (cash), بطاقة ائتمان (card), المحفظة (wallet + balance), نقاط الولاء (points + balance) |
| **Add Card** | Button + form (card number, expiry, CVV) |
| **Continue** | `التالي` |

#### Step 4 — Review

| Zone | Description |
|------|-------------|
| **Header** | `مراجعة الطلب` |
| **Order Summary** | Items, address, time, payment — all read-only with edit pencil icons |
| **Total Breakdown** | Subtotal, delivery, discount, total |
| **Place Order** | `تأكيد الطلب` full-width `--color-primary` 48px. Spinner during submission. |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `RadioCard` | Address, payment, time slot selection |
| `TextField` | Address form fields + delivery instructions |
| `Chip` | Date pills, ASAP chip |
| `Dropdown` | Address label selector |
| `ProgressStepper` | 4-step indicator (optional) |
| `PlaceOrderButton` | Full-width primary CTA |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Step title | `Headline Small` | `تأكيد العنوان` / `وقت التوصيل` / `طريقة الدفع` / `مراجعة الطلب` | 24px Bold |
| Address label | `Label Large` | `المنزل` | 14px Medium |
| Address text | `Body Medium` | `١٥ شارع المطرية، شبرا` | 14px Regular |
| Input label | `Label Medium` | `الشارع` | 12px Medium |
| Input value | `Body Large` | `شارع الجمهورية` | 16px Regular |
| Dropdown placeholder | `Body Large` | `اختر التصنيف` | 16px Regular |
| Time slot | `Body Large` | `٩-١٠ ص` | 16px Regular |
| ASAP label | `Label Large` | `أسرع وقت` | 14px Medium |
| Payment method | `Title Small` | `الدفع عند الاستلام` | 14px Medium |
| Continue | `Label Large` | `التالي` | 14px Medium |
| Place order | `Label Large` | `تأكيد الطلب` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Step indicator active | `--color-primary` | #0F766E |
| Step indicator inactive | `--color-surface-variant` | #F1F5F9 |
| Radio selected | `--color-primary` | #0F766E |
| Input border | `--color-outline` | #D1D5DB |
| Input focus | `--color-primary` | #0F766E |
| Validation error | `--color-error` | #EF4444 |
| Place order btn | `--color-primary` | #0F766E |
| Edit pencil | `--color-text-secondary` | #6B7280 |
| Progress accent | `--color-accent` | #F97316 |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton for step content during transitions |
| **Validation error** | Red border + error text below invalid fields |
| **Server error** | Snackbar `حدث خطأ. حاول مرة أخرى.` |
| **Submitting** | Button shows spinner + `جاري تأكيد الطلب...` |
| **Success** | Transition to Order Confirmation screen |

#### RTL Specifics

- Form labels on **right** side of inputs
- Radio button on **right** of card content
- Back arrow in header points **right**
- Pencil edit icon on **left** side of read-only fields (trailing)
- Map is not mirrored (GPS coordinates are direction-agnostic)

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Delivery fee | Single line | Per-store breakdown |
| Min order check | Single check | Per-store validation |
| Address form | Same | Same |
| Time slots | Same | Same |
| Payment | Same | Same |
| Review | Single store items | Items grouped by store |

---

### Screen: Live Order Tracking

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Full-Screen Map** | Background layer. Store pin (teal `--color-primary`), customer pin (blue), driver pin (motorcycle icon, animated movement). Route polyline: `--color-primary` dashed. | Full screen |
| **2. Top Card** | Slides down from top. Driver photo 40px circle, name, vehicle type. Call icon + Chat icon (`--color-primary`). | 80px |
| **3. Map Layer** | Map fills entire screen behind top and bottom cards | Remaining |
| **4. Bottom Card** | Fixed bottom. `طلبك في الطريق` status headline. ETA countdown `٨ دقائق` large. Status timeline: تم التوصيل ✓ → تم التجهيز ✓ → تم الاستلام ✓ → في الطريق (active) → تم التوصيل. `مشاركة التتبع` link. | 200px |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `MapView` | Full-screen map with pins + route |
| `DriverInfoCard` | Top slide-down card with photo + actions |
| `StatusCard` | Bottom card with timeline |
| `CallButton` | Phone icon FAB |
| `ChatButton` | Message icon FAB |
| `StatusStep` | Timeline step (completed/active/pending) |
| `Countdown` | Large ETA display |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Driver name | `Title Small` | `أحمد علي` | 14px Bold |
| Vehicle type | `Body Small` | `سكوتر` | 12px Regular |
| Status headline | `Headline Small` | `طلبك في الطريق` | 24px Bold |
| ETA | `Display Small` | `٨ دقائق` | 36px Bold |
| Timeline step complete | `Label Medium` | `تم التجهيز` | 12px Medium |
| Timeline step active | `Label Medium` | `في الطريق` | 12px Bold |
| Timeline step pending | `Label Medium` | `تم التوصيل` | 12px Regular |
| Share link | `Label Large` | `مشاركة التتبع` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Store pin | `--color-primary` | #0F766E |
| Route polyline | `--color-primary` | #0F766E (dashed) |
| Call/chat icons | `--color-primary` | #0F766E |
| Timeline complete | `--color-success` | #22C55E |
| Timeline active | `--color-accent` | #F97316 |
| Timeline pending | `--color-text-disabled` | #9CA3AF |
| ETA | `--color-accent` | #F97316 |
| Bottom card bg | `--color-surface` | #FFFFFF |
| Top card bg | `--color-surface` | #FFFFFF |

#### States

| Stage | Behaviour |
|-------|-----------|
| **Preparing** | Status: `يتم تجهيز طلبك`. Store info shown. No driver yet. Timeline: Placed ✓ |
| **Picked Up** | Driver assigned. Driver appears on map. Timeline: Placed ✓ → Prepared ✓ → Picked Up ✓ |
| **On the Way** | Driver moving. ETA countdown live. Timeline active step: في الطريق |
| **Delivered** | `تم التوصيل` success screen. Rating prompt: `قيم تجربتك`. Confetti animation. |
| **Delayed** | `تأخير ١٠ دقائق` warning notification (snackbar). ETA updated in orange. |
| **Error** | `تعذر تحديث موقع السائق` with retry |

#### RTL Specifics

- Timeline flows right→left (completed on right, pending on left)
- Call/chat icons arranged RTL order
- Status text is Arabic (no mirror ambiguity)
- Map is not mirrored

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Pickup location | Single store | Primary store (or warehouse) |
| Route | Store→Customer | First pickup→last drop |
| Driver | Single driver | Single driver (batched) or multiple |

---

## DRIVER APP

---

### Screen: Driver Dashboard

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Header** | `--color-primary` background. `شبرا إكسبرس` logo left, notification bell right. | 56px |
| **2. Status Toggle** | Large pill 60px. `متصل` green (`--color-success`) / `غير متصل` gray. Tappable. Green glow when online. | 60px |
| **3. Earnings Today** | `٣٢٥ ج.م` — Headline Large bold | 48px |
| **4. Trips Count** | `١٢ توصيلة` below earnings | 24px |
| **5. Stats Row** | 3 mini-cards horizontal: ساعات العمل `٦.٥ س`, التقييم `٤.٨ ⭐`, الإيرادات `٣٢٥ ج.م.` | 80px |
| **6. Recent Activity** | Section `آخر الرحلات`. List: store name, amount, time ago. | Variable |
| **7. Bottom Tab Bar** | Dashboard (active), Orders, Profile | 64px |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `AppBar` | Primary header with logo + bell |
| `StatusToggle` | Large online/offline pill |
| `StatCard` | Mini stat card with icon + value + label |
| `ActivityList` | Recent deliveries list |
| `BottomNavigation` | 3-tab bar |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Status online | `Label Large` | `متصل` | 14px Medium |
| Status offline | `Label Large` | `غير متصل` | 14px Medium |
| Earnings value | `Headline Large` | `٣٢٥ ج.م` | 32px Bold |
| Trips count | `Body Medium` | `١٢ توصيلة` | 14px Regular |
| Stat value | `Title Large` | `٦.٥ س` | 22px Bold |
| Stat label | `Caption` | `ساعات العمل` | 12px Regular |
| Section title | `Title Medium` | `آخر الرحلات` | 16px Medium |
| Activity store | `Body Large` | `بقالة المطرية` | 14px Regular |
| Activity amount | `Title Small` | `٣٥ ج.م` | 14px Bold |
| Tab label | `Label Medium` | `الطلبات` | 12px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Header bg | `--color-primary` | #0F766E |
| Online toggle | `--color-success` | #22C55E |
| Offline toggle | `--color-surface-variant` | #F1F5F9 |
| Online glow | `--color-success` + opacity | rgba(34,197,94,0.2) |
| Stat card bg | `--color-surface` | #FFFFFF |
| Active tab | `--color-primary` | #0F766E |

#### States

| State | Behaviour |
|-------|-----------|
| **Online** | Green toggle. Subtitle `بانتظار الطلبات...`. Incoming orders trigger full-screen overlay. |
| **Offline** | Gray toggle. Subtitle `غير متاح لتلقي الطلبات`. No incoming orders. |
| **First login** | `أكمل ملفك الشخصي للبدء` prompt card with `إكمال الملف` CTA |
| **Loading** | Skeleton for earnings, stats, activity list |

#### RTL Specifics

- Logo on **right** side of header, bell on **left**
- Stat cards ordered right→left
- Activity list: store name right, amount left
- Bottom tabs: Dashboard rightmost

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Pickup | Single location | Multiple pickups |
| Activity list shows | Same store | Various store names |

---

### Screen: Incoming Order Alert

#### Visual Description (Full-Screen Overlay)

| Zone | Description |
|------|-------------|
| **Background Scrim** | Semi-transparent black (rgba(0,0,0,0.5)) |
| **Alert Card** | Centered, 85% width, white surface, 16px radius |
| **Header** | `طلب جديد!` in `--color-primary`. Pulsing bell icon animation. |
| **Store Info** | Store name + `٢.٣ كم` distance |
| **Order Summary** | `٧ منتجات` + `٨٥ ج.م.` |
| **Estimated Time** | `١٥-٢٠ دقيقة` |
| **Earnings** | `١٥ ج.م. (التوصيل) + ٥ ج.م. (بقشيش)` |
| **Countdown Timer** | `٠:٢٥` remaining to accept |
| **Actions** | `قبول` (`--color-primary`, large) / `رفض` (outlined, red text) |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `Scrim` | Semi-transparent overlay |
| `Dialog` | Centered alert card |
| `Badge` | Pulsing bell icon |
| `Countdown` | Timer display |
| `ButtonPrimary` | Accept button |
| `ButtonOutlined` | Reject button (error) |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Alert title | `Headline Small` | `طلب جديد!` | 24px Bold |
| Store name | `Title Medium` | `بقالة المطرية` | 16px Medium |
| Distance | `Body Small` | `٢.٣ كم` | 12px Regular |
| Items count | `Body Large` | `٧ منتجات` | 14px Regular |
| Order value | `Title Large` | `٨٥ ج.م` | 22px Bold |
| ETA | `Body Large` | `١٥-٢٠ دقيقة` | 14px Regular |
| Earnings | `Title Small` | `١٥ ج.م. (التوصيل) + ٥ ج.م. (بقشيش)` | 14px Bold |
| Timer | `Display Small` | `٠:٢٥` | 36px Bold |
| Accept | `Label Large` | `قبول` | 14px Medium |
| Reject | `Label Large` | `رفض` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Scrim | Black 50% | rgba(0,0,0,0.5) |
| Card bg | `--color-surface` | #FFFFFF |
| Alert title | `--color-primary` | #0F766E |
| Bell icon | `--color-accent` | #F97316 |
| Earnings | `--color-success` | #22C55E |
| Timer urgent (<10s) | `--color-error` | #EF4444 |
| Accept btn | `--color-primary` | #0F766E |
| Reject text | `--color-error` | #EF4444 |
| Reject border | `--color-error` | #EF4444 |

#### States

| State | Behaviour |
|-------|-----------|
| **Timer running** | Countdown decrements every second. |
| **Timer < 10s** | Countdown turns red, pulse animation speeds up. |
| **Timer expired** | `انتهى الوقت` shown, card auto-dismisses after 2s, order auto-declined. |
| **Accepted** | Card shrinks and transitions to Active Delivery screen. |
| **Rejected** | Card slides out. Reason dialog optional (`لماذا؟`). |

#### RTL Specifics

- Card content right-aligned
- Timer centered
- Accept button on **right**, Reject on **left** (RTL standard)

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Store info | Always same store | Different stores |
| Distance | Pickup→customer | Store→driver current location |

---

### Screen: Active Delivery — Navigation

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Full-Screen Map** | Turn-by-turn navigation, route polyline, driver pin, destination pin | Full |
| **2. Top Bar** | Store/customer name, distance remaining `١.٢ كم` | 48px |
| **3. Order Summary Card** | Collapsible. Items list with quantities. | Variable |
| **4. Bottom Action Card** | Stage-dependent (see below). | 200px |
| **5. Call FAB** | Floating phone icon button (`--color-primary`) | 56px |

#### Stage Progression

| Stage | Action Card Content | Button |
|-------|-------------------|--------|
| **1 — Go to Store** | `توجه إلى المتجر` + store address | `وصلت إلى المتجر` |
| **2 — Confirm Pickup** | `تأكيد الاستلام` + checkbox items list | `تأكيد` |
| **3 — Go to Customer** | `توجه إلى العميل` + customer address | `وصلت` |
| **4 — Confirm Delivery** | `تم التوصيل` + payment collection (COD amount) | `تأكيد التسليم` |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `MapView` | Navigation map with turn-by-turn |
| `ActionCard` | Bottom card, content changes by stage |
| `CheckboxList` | Items to confirm at pickup |
| `FAB` | Call customer button |
| `Collapsible` | Order summary card |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Top bar location | `Body Large` | `بقالة المطرية` | 14px Regular |
| Distance | `Label Large` | `١.٢ كم` | 14px Medium |
| Stage title | `Headline Small` | `توجه إلى المتجر` | 24px Bold |
| Address | `Body Medium` | `١٥ شارع المطرية` | 14px Regular |
| Item name | `Body Large` | `تفاح أحمر × ٢` | 14px Regular |
| Action btn | `Label Large` | `وصلت إلى المتجر` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Route line | `--color-primary` | #0F766E |
| Destination pin | `--color-accent` | #F97316 |
| FAB bg | `--color-primary` | #0F766E |
| Stage title | `--color-text-primary` | #111827 |
| Action btn bg | `--color-primary` | #0F766E |
| Completed stage | `--color-success` | #22C55E |

#### States

| Stage | Behaviour |
|-------|-----------|
| **Stage 1** | Map shows route to store. Tap `وصلت` → transition to Stage 2. |
| **Stage 2** | Items list with checkboxes. All must be checked to enable `تأكيد`. |
| **Stage 3** | Map shows route to customer. `وصلت` button. |
| **Stage 4** | COD collection input (if applicable). `تأكيد التسليم` finalizes. |
| **Payment collected** | Receipt captured or cash confirmed. |
| **Complete** | `تم التوصيل بنجاح!` celebration screen. |

#### RTL Specifics

- Top bar: location name right-aligned, distance left
- Item checkboxes on **right** side
- Call FAB positioned bottom-left (mirror of LTR bottom-right)

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Pickups | 1 store | Multiple stores (batched deliveries) |
| Route | Direct | Multi-stop route optimization |

---

## STORE DASHBOARD

---

### Screen: Dashboard Home (Web)

#### Visual Description (Top → Bottom, Left→Right)

| Zone | Description | Width |
|------|-------------|-------|
| **1. Left Sidebar** | 240px. Navigation items with icons. Active state highlighted `--color-primary-container`. Items: الرئيسية, الطلبات, المنتجات, العملاء, التقارير, الإعدادات. | 240px |
| **2. Top Bar** | 64px. `لوحة التحكم` title left, global search center, notification bell + store name + avatar right. | Remaining |
| **3. KPI Row** | 4 cards. طلبات اليوم `٤٧ ↑١٢٪`, الإيرادات `١٢٬٤٥٠ ج.م. ↑٨٪`, العملاء `٣٢ ↑١٥٪`, المنتجات منخفضة المخزون `٨ ⚠️`. Each: icon top-left, value Title Large, label Caption. | Remaining |
| **4. Charts Row** | 2 columns. Left: `المبيعات خلال ٧ أيام` line chart (`--color-primary` line). Right: `حالة الطلبات` donut chart (color-coded). | Remaining |
| **5. Recent Orders Table** | Columns: رقم الطلب, العميل, المنتجات, الإجمالي, الحالة, الوقت. Status pills color-coded. Last 10. `عرض الكل` link. | Remaining |
| **6. Low Stock Alerts** | Section with product cards needing restock. Stock level bar, `طلب من المورد` button. | Remaining |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `Sidebar` | 240px nav panel |
| `AppBar` | Top bar with search + profile |
| `KPICard` | Metric card with icon, value, trend |
| `LineChart` | 7-day sales chart |
| `DonutChart` | Order status distribution |
| `DataTable` | Recent orders table |
| `StatusPill` | Colored order status badge |
| `AlertCard` | Low stock product card |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Dashboard title | `Title Large` | `لوحة التحكم` | 22px Bold |
| KPI value | `Title Large` | `٤٧` | 22px Bold |
| KPI trend | `Label Large` | `↑ ١٢٪` | 14px Medium |
| KPI label | `Caption` | `طلبات اليوم` | 12px Regular |
| Chart title | `Title Medium` | `المبيعات خلال ٧ أيام` | 16px Medium |
| Table header | `Label Medium` | `رقم الطلب` | 12px Medium |
| Table cell | `Body Medium` | `#١٢٣٤٥` | 14px Regular |
| Status text | `Label Small` | `قيد التنفيذ` | 11px Medium |
| Section title | `Title Medium` | `منتجات منخفضة المخزون` | 16px Medium |
| Sidebar item | `Label Large` | `المنتجات` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Sidebar bg | `--color-surface` | #FFFFFF |
| Active nav item | `--color-primary-container` | #CCFBF1 |
| Active nav icon | `--color-primary` | #0F766E |
| Chart line | `--color-primary` | #0F766E |
| Donut segment 1 | `--color-primary` | #0F766E |
| Donut segment 2 | `--color-accent` | #F97316 |
| Donut segment 3 | `--color-warning` | #F59E0B |
| Donut segment 4 | `--color-success` | #22C55E |
| Donut segment 5 | `--color-error` | #EF4444 |
| Low stock text | `--color-warning` | #F59E0B |
| Critical stock | `--color-error` | #EF4444 |
| Positive trend | `--color-success` | #22C55E |
| Negative trend | `--color-error` | #EF4444 |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton for KPI cards, chart areas, table rows |
| **Error** | `تعذر تحميل البيانات` with `إعادة المحاولة` button |
| **Empty (new store)** | `مرحباً! ابدأ بإضافة منتجاتك` welcome card + `إضافة منتج` CTA |
| **No orders yet** | Empty state in orders table: `لا توجد طلبات بعد` |

#### RTL Specifics

- Sidebar on **right** side (mirrored from LTR left sidebar)
- Navigation flows right→left: top items first on right
- Table columns: rightmost column is first
- Charts: x-axis labels right→left (dates reverse)
- KPI cards ordered right→left

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| This screen | N/A (store dashboard is inherently single-store) | N/A |
| KPIs | Same | Same |

---

## ADMIN DASHBOARD

---

### Screen: Admin Dashboard Home

#### Visual Description (Top → Bottom, Left→Right)

| Zone | Description | Width |
|------|-------------|-------|
| **1. Left Sidebar** | 240px. Admin nav items: الرئيسية, المتاجر, السائقون, العملاء, الطلبات, المالية, الإعدادات, التقارير. | 240px |
| **2. Top Bar** | `شبرا إكسبرس — لوحة الإدارة` title. Global search, notifications, admin avatar. | Remaining |
| **3. Mode Badge** | `الوضع الحالي: متعدد المتاجر` with `تغيير` link → mode switch dialog. | Remaining |
| **4. KPI Row** | 5 cards: إجمالي الطلبات `٢٣٬٤٥٠` (اليوم `٨٢٠`), المتاجر النشطة `٣٤/٤٢`, السائقون النشطون `٨٩/١٢٠`, الإيرادات `١٫٢ م ج.م.`, العملاء `٤٥٬٦٧٠`. | Remaining |
| **5. Charts Grid** | 2×2 grid. Orders trend (line, 30 days), Revenue by store (horizontal bar, top 10), Order status (donut), Customer growth (area, monthly). | Remaining |
| **6. Recent Activity Feed** | Scrollable platform events: new stores, driver approvals, large orders, support tickets. Timestamped. | Remaining |
| **7. Pending Actions Card** | `٢٣ متجر بانتظار الموافقة` + `١٥ سائق بانتظار توثيق المستندات` with actionable `مراجعة` links. | Remaining |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `Sidebar` | 240px nav panel (admin items) |
| `AppBar` | Top bar with admin branding |
| `Badge` | Mode indicator |
| `KPICard` | 5-card KPI row |
| `LineChart` | Orders trend |
| `BarChart` | Revenue by store |
| `DonutChart` | Order status |
| `AreaChart` | Customer growth |
| `ActivityFeed` | Time-stamped event list |
| `ActionCard` | Pending approvals summary |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Title | `Title Large` | `شبرا إكسبرس — لوحة الإدارة` | 22px Bold |
| Mode badge | `Label Large` | `الوضع الحالي: متعدد المتاجر` | 14px Medium |
| Mode change link | `Label Large` | `تغيير` | 14px Medium |
| KPI value | `Title Large` | `٢٣٬٤٥٠` | 22px Bold |
| KPI sub | `Body Small` | `اليوم: ٨٢٠` | 12px Regular |
| KPI label | `Caption` | `إجمالي الطلبات` | 12px Regular |
| Chart title | `Title Medium` | `المبيعات خلال ٣٠ يوماً` | 16px Medium |
| Activity text | `Body Medium` | `انضم متجر جديد: بقالة المطرية` | 14px Regular |
| Activity time | `Caption` | `منذ ٥ دقائق` | 12px Regular |
| Action count | `Headline Small` | `٢٣` | 24px Bold |
| Action label | `Body Large` | `متجر بانتظار الموافقة` | 14px Regular |
| Action link | `Label Large` | `مراجعة` | 14px Medium |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Sidebar bg | `--color-surface` | #FFFFFF |
| Active nav | `--color-primary-container` | #CCFBF1 |
| KPI accent | `--color-primary` | #0F766E |
| Chart primary | `--color-primary` | #0F766E |
| Chart accent | `--color-accent` | #F97316 |
| Activity new | `--color-primary` | #0F766E |
| Pending badge | `--color-warning` | #F59E0B |
| Urgent badge | `--color-error` | #EF4444 |
| Analytics bg | `--color-surface` | #FFFFFF |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton for KPI row, chart containers, activity feed |
| **Error** | `تعذر تحميل البيانات` with `إعادة المحاولة` button |
| **Empty (launch)** | `مرحباً! المنصة جاهزة لبدء التشغيل` — add first store CTA |
| **Mode switch** | Dialog: `تغيير وضع المنصة` with Single Store / Multi Vendor selection |

#### RTL Specifics

- Sidebar on **right** side
- Charts x-axis reversed for Arabic date labels
- Activity feed: newest on **top** (same as LTR)
- Pending action cards ordered right→left

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Mode badge | `الوضع الحالي: متجر واحد` | `الوضع الحالي: متعدد المتاجر` |
| KPI: stores | N/A | Active/total stores shown |
| Revenue chart | Single store revenue | By-store breakdown |
| Store management | Limited (single store) | Full multi-store management |

---

### Screen: Store Management Detail

#### Visual Description (Top → Bottom)

| Zone | Description |
|------|-------------|
| **1. Store Header** | Cover image (banner), store logo 80px circle, store name, category tag, status badge (نشط/معلق — green/yellow). |
| **2. Tabs Row** | نظرة عامة, المنتجات, الطلبات, المالية, الإعدادات — horizontally scrollable tab bar. |
| **3. Overview Tab (default)** | KPI mini-cards (الطلبات, الإيرادات, التقييم, العملاء). Performance chart (revenue 30 days). Recent orders table. |
| **4. Finances Tab** | Commission rate display + `تعديل` button. Earnings breakdown: store vs platform. Payout history table with date, amount, status. |
| **5. Settings Tab** | Store status toggle (نشط/معلق/مغلق). Store hours picker. Delivery zone map configuration. Commission override slider. |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `CoverImage` | Store banner header |
| `Avatar` | Store logo (80px) |
| `StatusBadge` | Active/suspended status |
| `TabBar` | Horizontal scrollable tabs |
| `KPICard` | Mini metric cards |
| `Chart` | Revenue line chart |
| `DataTable` | Orders + payout history |
| `Toggle` | Store status switch |
| `Slider` | Commission override |
| `TimePicker` | Store hours |
| `MapZone` | Delivery zone drawing |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Store name | `Headline Small` | `بقالة المطرية` | 24px Bold |
| Category | `Label Large` | `بقالة` | 14px Medium |
| Status | `Label Medium` | `نشط` | 12px Medium |
| Tab label | `Label Large` | `نظرة عامة` | 14px Medium |
| KPI value | `Title Medium` | `٣٤٢` | 16px Bold |
| KPI label | `Caption` | `الطلبات` | 12px Regular |
| Section title | `Title Medium` | `الأرباح الأخيرة` | 16px Medium |
| Table header | `Label Medium` | `التاريخ` | 12px Medium |
| Commission label | `Body Large` | `نسبة العمولة` | 14px Regular |
| Commission value | `Title Medium` | `١٥٪` | 16px Bold |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Active badge | `--color-success` | #22C55E |
| Suspended badge | `--color-warning` | #F59E0B |
| Closed badge | `--color-error` | #EF4444 |
| Tab active ink | `--color-primary` | #0F766E |
| Tab indicator | `--color-primary` | #0F766E |
| Commission accent | `--color-accent` | #F97316 |
| Store earnings | `--color-primary` | #0F766E |
| Platform earnings | `--color-accent` | #F97316 |

#### States

| State | Behaviour |
|-------|-----------|
| **Loading** | Skeleton for store header, tabs content |
| **Store not found** | Error state: `المتجر غير موجود` with back link |
| **Suspended store** | Warning banner: `هذا المتجر معلق. الطلبات الجديدة موقوفة.` |
| **Empty data** | `لا توجد بيانات بعد` for each tab |

#### RTL Specifics

- Tabs scroll direction starts from right edge
- Store header: logo on right, name next to it
- Table columns right→left
- Status badge on left side of header (trailing)

#### Mode Variations

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| Store management | N/A (only one store) | Full management per-store |
| Commission | Fixed or not applicable | Configurable per-store |
| This screen | Not used in single mode | Core admin feature |

---

## PLATFORM OVERVIEW (index.html / Launcher)

### Screen: Shubra Express Platform Overview

#### Visual Description (Top → Bottom)

| Zone | Description | Height |
|------|-------------|--------|
| **1. Hero Section** | Full-width `--color-primary` gradient. Shubra Express logo + logotype. Tagline `منصة توصيل البقالة الأولى في شبرا الخيمة`. | 400px |
| **2. Platform Cards** | 2×2 grid. Each card: icon (phone mockup, motorcycle, monitor, settings), platform name, description, `عرض التصميم` button. Hover elevation lift. | Variable |
| **3. Design System Link** | `مراجعة نظام التصميم` button — links to design system docs. | 80px |
| **4. Screens Table** | Table with all phase documents, descriptions, and links. | Variable |
| **5. Footer** | `شبرا إكسبرس © ٢٠٢٦ — جميع الحقوق محفوظة` | 64px |

#### Cards Content

| Card | Icon | Title | Description | Link |
|------|------|-------|-------------|------|
| 1 | 📱 Phone | تطبيق العميل | تصفح واطلب البقالة بسهولة | `/customer` |
| 2 | 🏍️ Motorcycle | تطبيق السائق | توصيل الطلبات بسرعة وكفاءة | `/driver` |
| 3 | 🖥️ Monitor | لوحة المتجر | إدارة متجرك وتحليل مبيعاتك | `/store` |
| 4 | ⚙️ Settings | لوحة الإدارة | التحكم الكامل في المنصة | `/admin` |

#### Component Mapping

| Component | Instance |
|-----------|----------|
| `HeroSection` | Primary gradient banner with logo |
| `CardGrid` | 2×2 platform selection cards |
| `Button` | "عرض التصميم" CTA per card |
| `Table` | Design files reference table |
| `Footer` | Copyright bar |

#### Typography

| Element | Type Role | Text | Size/Weight |
|---------|-----------|------|-------------|
| Tagline | `Headline Medium` | `منصة توصيل البقالة الأولى في شبرا الخيمة` | 28px Bold |
| Card title | `Title Large` | `تطبيق العميل` | 22px Bold |
| Card description | `Body Large` | `تصفح واطلب البقالة` | 14px Regular |
| Card CTA | `Label Large` | `عرض التصميم` | 14px Medium |
| DS link | `Label Large` | `مراجعة نظام التصميم` | 14px Medium |
| Footer | `Caption` | `شبرا إكسبرس © ٢٠٢٦ — جميع الحقوق محفوظة` | 12px Regular |

#### Color Usage

| Element | Token | Value |
|---------|-------|-------|
| Hero bg | `--color-primary` | #0F766E |
| Hero text | `--color-on-primary` | #FFFFFF |
| Card bg | `--color-surface` | #FFFFFF |
| Card hover shadow | `--elevation-3` | 0 4px 12px rgba(0,0,0,0.15) |
| Card icon area | `--color-primary-container` | #CCFBF1 |
| CTA button | `--color-primary` | #0F766E |
| Footer bg | `--color-text-primary` | #111827 |
| Footer text | White | #FFFFFF |

---

## DESIGN TOKENS REFERENCE TABLE

| Screen | Dominant Color | Secondary | Accent Use |
|--------|---------------|-----------|------------|
| Splash | Primary `#0F766E` | Surface `#FFFFFF` | None |
| Home | Primary header `#0F766E` | Background `#F8FAFC` | Promo carousel `#F97316` |
| Product Detail | Surface `#FFFFFF` | Text `#111827` | Rating stars `#F97316` |
| Cart | Surface `#FFFFFF` | Background `#F8FAFC` | Discount `#F97316` |
| Checkout | Background `#F8FAFC` | Surface `#FFFFFF` | Progress `#F97316` |
| Order Tracking | Map background | Primary header `#0F766E` | ETA `#F97316` |
| Driver Dashboard | Primary header `#0F766E` | Surface `#FFFFFF` | Online toggle `#22C55E` |
| Driver Alert | Scrim overlay | Surface `#FFFFFF` | Timer `#F97316` |
| Driver Navigation | Map background | Primary `#0F766E` | Destination pin `#F97316` |
| Store Dashboard | Background `#F8FAFC` | Sidebar `#FFFFFF` | Charts `#0F766E` |
| Admin Dashboard | Background `#F8FAFC` | Sidebar `#FFFFFF` | Analytics `#0F766E` |
| Store Detail | Background `#F8FAFC` | Surface `#FFFFFF` | Commission `#F97316` |
| Platform Overview | Primary hero `#0F766E` | Surface `#FFFFFF` | Card icons `#0F766E` |

---

## DELIVERABLES

- [x] Customer App: Home, Product Details, Cart, Checkout, Order Tracking (5 screens)
- [x] Driver App: Dashboard, Incoming Order, Navigation (3 screens)
- [x] Store Dashboard: Dashboard Home (1 screen)
- [x] Admin Dashboard: Dashboard Home, Store Management (2 screens)
- [x] Platform Overview (launcher page)
- [x] Design Tokens Reference Table

## REVIEW CHECKLIST

- [ ] Every screen uses the design system tokens consistently
- [ ] Color usage follows the brand palette (`#0F766E`, `#10B981`, `#F97316`, etc.)
- [ ] Arabic text is used throughout (primary language)
- [ ] RTL layout is applied to every screen
- [ ] States (loading, empty, error) defined for each screen
- [ ] Single Store / Multi Vendor variations documented
- [ ] Screen flows match the user flows from Phase 3

---

*Shubra Express — Phase 6: High Fidelity Screens • Version 1.0 • 2026*
