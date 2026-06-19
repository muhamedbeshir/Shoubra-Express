# Phase 3: User Flows — Shubra Express

> Enterprise hyperlocal grocery delivery platform, Shubra El Kheima, Egypt.
> RTL-first, Arabic primary, 4 platforms (Customer, Driver, Store, Admin).

---

## Flow 1: Customer Registration & OTP Verification

**Goal**: Create new customer account with phone verification
**Trigger**: User taps "إنشاء حساب" (Create Account) / "تسجيل" (Register)
**Actors**: Unregistered customer, SMS gateway
**Preconditions**: App installed, network connected, no existing session

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open app → Tap "إنشاء حساب" | Show registration screen: phone number input (Egyptian format: +20 1XX XXX XXXX) | → 2 |
| 2 | Enter phone number → Tap "إرسال رمز" (Send Code) | Validate format (01X XXX XXXX). Send OTP via SMS. Start 60s resend cooldown timer. | → 3 or [alt 1] |
| 3 | Receive SMS → Tap auto-detect OTP OR enter 6-digit code manually | Verify OTP match + expiry (5 min). On success, show personal info form. | → 4 or [alt 2] |
| 4 | Enter name (required), email (optional), date of birth (optional) | Validate fields. Name: Arabic/English, 2-50 chars. | → 5 |
| 5 | Select preferred language (العربية / English) | Store language preference in profile. Apply RTL/LTR layout toggle. | → 6 |
| 6 | System requests location permission | Show rationale dialog: "نحتاج موقعك لعرض المتاجر القريبة" (We need your location to show nearby stores). | → 7 or [alt 3] |
| 7 | Grant location permission OR skip | If granted: reverse-geocode to detect city/neighborhood. If skipped: prompt address entry. | → 8 |
| 8 | Show success screen with confetti animation | Create account. Issue auth token. Set session. Navigate to Onboarding (Flow 17) or Home. | → Done |

**Postconditions**: Account created, user authenticated, session active, language & location preferences stored.

**Alternative Paths**:
- **[alt 1] Invalid phone number**: Show inline error "رقم الهاتف غير صحيح" (Invalid phone number). Allow edit. Re-validate on tap.
- **[alt 2] OTP expired (5 min)**: Show "انتهت صلاحية الرمز" (Code expired). Offer "إعادة إرسال" (Resend) button. Reset timer.
- **[alt 3] Location permission denied**: Show "يمكنك إضافة عنوانك لاحقاً" (You can add your address later). Skip to Home with empty address book.
- **[alt 4] Social login**: Offer Google/Apple sign-in buttons below phone input. Social → pre-fill name/email → complete registration without OTP.
- **[alt 5] Wrong number entered**: "تعديل الرقم" (Edit Number) button on OTP screen returns to step 2 with number pre-filled.

**Edge Cases**:
- **Invalid phone format**: Must match Egyptian mobile regex `^01[0-9]{9}$`. Show mask placeholder `01X XXX XXXX`.
- **OTP max resend attempts (5)**: After 5 resends, lock for 30 min. Show "تم تجاوز الحد الأقصى للمحاولات. حاول بعد 30 دقيقة" (Max attempts exceeded. Try after 30 min).
- **Number already registered**: Detect on phone entry. Show "هذا الرقم مسجل بالفعل. هل تريد تسجيل الدخول؟" (Number already registered. Login instead?) → redirect to Flow 2.
- **Network failure during OTP send**: Retry automatically 3x. Then show "فشل الاتصال. تحقق من اتصالك بالإنترنت" (Connection failed. Check network).
- **SMS not delivered**: Offer "اتصل بي" (Call Me) fallback — voice OTP via automated call.
- **Dark pattern warning**: No auto-subscribe to SMS promotions during registration. Must be explicit opt-in checkbox after account creation.

---

## Flow 2: Customer Login

**Goal**: Authenticate returning customer
**Trigger**: User taps "تسجيل الدخول" (Login)
**Actors**: Registered customer, SMS gateway
**Preconditions**: Existing account, network connected

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Enter phone number (pre-filled from last session if "Remember Me" was active) | Validate format. Show login mode toggle: password login / OTP login. | → 2 |
| 2a | **Password mode**: Enter password → Tap "تسجيل الدخول" | Verify credentials. On failure, increment failed attempt counter. | → 3 or [alt 1] |
| 2b | **OTP mode**: Tap "تسجيل الدخول برمز" → receive OTP → enter code | Send OTP via SMS. Verify match. | → 3 or [alt 2] |
| 3 | Toggle "تذكرني" (Remember Me) — optional | If checked: persist refresh token on device for 30 days. | → 4 |
| 4 | Success → Redirect to Home screen | Restore cart from last session. Show welcome back toast. | → Done |

**Postconditions**: User authenticated, session token issued, cart restored from local storage.

**Alternative Paths**:
- **[alt 1] Forgot password**: Link "نسيت كلمة المرور؟" (Forgot password?) → OTP sent to phone → Enter OTP → Set new password → Login automatically.
- **[alt 2] OTP failed**: Same retry/expiry logic as Flow 1.
- **[alt 3] Lockout (15 min)**: After 5 failed login attempts, show "تم قفل الحساب لمدة 15 دقيقة لأمانك" (Account locked for 15 min for security). Countdown timer shown. Option: "إعادة تعيين كلمة المرور" (Reset password) bypasses lockout.

**Edge Cases**:
- **Session expired**: On 401 response from any API → redirect to login with toast "انتهت الجلسة. سجل الدخول مرة أخرى" (Session expired. Login again).
- **Remember Me with device change**: Require OTP verification on new device even with valid refresh token.
- **Multi-session allowed**: Same account on multiple devices — concurrent sessions permitted for family shared accounts.

---

## Flow 3: Store & Product Browsing (Multi Vendor Mode)

**Goal**: Browse vendors and their products
**Trigger**: User opens app → Home screen loads
**Actors**: Customer
**Preconditions**: User authenticated, location known

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Home screen loads | Fetch nearby stores (≤10 km radius). Sort by featured, rating, distance. Show horizontal scroll: "متاجر مميزة" (Featured Stores), "الأقرب إليك" (Nearest to You). | → 2 |
| 2 | Tap category chip (خضروات, لحوم, ألبان, etc.) | Filter stores by category. Show loading skeleton. | → 3 |
| 3 | Tap a store card | Navigate to store detail page. Show: store name, rating (★X.X), distance, delivery fee, minimum order, estimated delivery time, store banner image. | → 4 |
| 4 | Browse store products | Show products in grid/list. Grouped by categories/subcategories within store. Each product card: image, name, unit (1kg, piece), price, quantity selector. | → 5 |
| 5 | Tap product | Open product detail sheet/modal: multi-image gallery, full description, available variations (size/weight), price per unit, stock indicator ("متوفر" / "نفد من المخزون"), add to cart button. | → 6 or Flow 5 |
| 6 | Adjust quantity with +/- stepper | Clamp between 1 and available stock. Show "أضف إلى السلة" (Add to Cart). | → [add to cart] |

**Postconditions**: Products visible in cart. Badge updated.

**Alternative Paths**:
- **[alt 1] Search within store**: Search bar at top of store detail page → Flow 4 (filtered to this store).
- **[alt 2] Single Store variant**: If platform is Single Store mode, Home directly shows product aisles/categories instead of store list. Flow: Home → Categories → Products → Detail.
- **[alt 3] Store closed**: Show "المتجر مغلق الآن" (Store is currently closed) with open hours. Disable "Add to Cart" buttons.

**Edge Cases**:
- **No stores in area**: Show empty state "عذراً، لا توجد متاجر في منطقتك بعد" (Sorry, no stores in your area yet). Offer "أبلغني عند التوفر" (Notify me when available).
- **Store with 0 products**: Show as listed but card has disabled "تصفح" (Browse) button.
- **Product out of stock**: Show "نفد من المخزون" (Out of stock) overlay on product card. Disable add to cart.
- **Slow connection**: Show skeleton loading (8 placeholder cards) while store/product images lazy load.

---

## Flow 4: Search

**Goal**: Find products, stores, or categories quickly
**Trigger**: User taps search bar (always visible in bottom tab nav or header)
**Actors**: Customer
**Preconditions**: App loaded, location set

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Tap search bar | Expand search overlay. Focus input. Show recent searches (5) and trending products (10) with fire icon. | → 2 or → 3 |
| 2 | Tap recent/search history item | Pre-fill query. Execute search immediately. | → 4 |
| 3 | Type query (Arabic or English transliteration) | Show real-time suggestions at 300ms debounce. Include: product names, store names, category names. Highlight matched text. Support transliteration: "tamatem" → "طماطم". Show max 8 suggestions. | → 4 or → 3 (continue typing) |
| 4 | Tap search submit (keyboard enter) or tap suggestion | Execute full search. Show results tabbed: المنتجات (Products), المتاجر (Stores), الفئات (Categories). | → 5 |
| 5 | Apply filters or sort | Filters: category, store, price range (slider: 0–500 EGP), rating (★3+, ★4+), delivery time (≤30 min, ≤60 min). Sort: الأكثر صلة (Relevance), السعر: الأقل أولاً (Price: Low), السعر: الأعلى أولاً (Price: High), التقييم (Rating), وقت التوصيل (Delivery Time). | → 6 |
| 6 | Tap result item | If product → Flow 3 Step 5. If store → Flow 3 Step 3. If category → Flow 3 Step 2. | → Done |

**Postconditions**: Search query saved to recent searches (max 20). User navigated to target.

**Alternative Paths**:
- **[alt 1] No results**: Show artwork + "لم نجد نتائج لـ \"{query}\"" (No results for "{query}"). Show suggestions: "هل تقصد؟" (Did you mean?) with corrected spelling. Show popular alternatives from same category.
- **[alt 2] Clear search**: Tap X button on input → clear query → return to suggestions.

**Edge Cases**:
- **Arabic transliteration deep support**: "tamatem", "tamaatem", "tamtam" → all resolve to "طماطم". Maintain lookup table for common Egyptian grocery terms.
- **Mixed Arabic/English query**: "حليب milk" → cross-match both.
- **Empty search**: Show recent searches + trending only. Never show "no results" on empty input.
- **Search with store filter active**: Scope search within selected store. Show "(في {store name})" in results header.

---

## Flow 5: Cart & Checkout Flow

**Goal**: Manage cart items and complete order placement
**Trigger**: User taps cart icon (badge with item count) or "أضف إلى السلة" (Add to Cart)
**Actors**: Customer, Payment gateway
**Preconditions**: User logged in, at least one item added to cart

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Add item to cart (from product detail or search) | Increment badge. Save to local cart (persisted). Show toast: "تمت الإضافة إلى السلة" (Added to cart) with undo button (3s). | → 2 or continue browsing |
| 2 | Tap cart icon (bottom nav or header) | Navigate to cart screen. **Multi Vendor**: items grouped by store with store header. Each group: store name, minimum order notice, delivery fee. | → 3 |
| 3 | Adjust quantities (stepper + or -) | Recalculate subtotal per store. Show total across all stores at bottom. Validate minimum order per store — if not met, show warning "الحد الأدنى للطلب {amount} EGP" (Minimum order {amount} EGP) with yellow banner. | → 4 |
| 4 | Enter promo code (optional) → Tap "تطبيق" (Apply) | Validate promo code. If valid → recalculate discounts. Show discount line item. See Flow 11 for promo details. | → 5 |
| 5 | Review order summary | Show: items list, subtotal, delivery fee(s), promo discount, grand total. | → 6 |
| 6 | Tap "متابعة" (Proceed) | Navigate to checkout screen. | → 7 |
| 7 | Select/Add delivery address | Show saved addresses. Or tap "إضافة عنوان جديد" (Add New Address). Use Egyptian format: المحافظة → المنطقة → الشارع → رقم المبنى → الطابق → الشقة → معلم بارز (Governorate → District → Street → Building → Floor → Apartment → Landmark). Validate within delivery zone. | → 8 |
| 8 | Select delivery time slot | Show available slots (date-based, 2-hour windows). Grey out full/elapsed slots. Default: أقرب موعد متاح (Earliest available). | → 9 |
| 9 | Select payment method | Show options: COD, Card, Wallet, Points. Show saved payment methods with last 4 digits. | → 10 or Flow 6 |
| 10 | Tap "تأكيد الطلب" (Place Order) | **Multi Vendor**: Show sub-orders per store. Option "دمج الطلبات" (Combine Orders) if same driver feasible, or "تقديم طلبات منفصلة" (Submit Separate Orders). | → 11 |
| 11 | Order submitted | Show order confirmation screen. Order number, estimated delivery time, payment method, store name(s). Button: "تتبع الطلب" (Track Order). | → Done |

**Postconditions**: Order(s) created in PENDING state. Notification sent to store(s). Cart cleared for placed items only (cross-store cart preserves items from unplaced stores if multi vendor with partial order).

**Alternative Paths**:
- **[alt 1] Empty cart**: Show empty state "سلتك فارغة" (Your cart is empty) + "تسوق الآن" (Shop Now) button → Home.
- **[alt 2] Edit address mid-checkout**: Tap "تعديل" (Edit) on address → update → return to checkout.
- **[alt 3] Change payment method**: Tap back on payment screen → select different method.

**Edge Cases**:
- **Out of stock during checkout**: Real-time stock check on "Place Order". If item now OOS, show "للأسف، {product} غير متوفر حالياً" (Sorry, {product} is unavailable) with option to remove or substitute.
- **Delivery address outside zone**: "عنوان التوصيل خارج منطقة التغطية" (Address outside delivery zone). Suggest nearest covered area.
- **Minimum order not met per store**: Block checkout for that store group. "الحد الأدنى لطلب {store} هو {amount} EGP. أضف {diff} EGP أخرى" (Minimum order for {store} is {amount} EGP. Add {diff} EGP more).
- **Promo code expired**: Toast "انتهت صلاحية الكود" (Code expired). Remove discount. Allow entering another code.
- **Payment timeout**: 10 min window to complete payment. After timeout → order moves to CANCELLED. User notified: "لم يتم تأكيد الدفع. تم إلغاء الطلب" (Payment not confirmed. Order cancelled).
- **Cart persistence**: Cart survives app close, network loss, device restart. Synced to server when user logs in on new device.

---

## Flow 6: Payment Flow

**Goal**: Complete payment for order
**Trigger**: User selects payment method and confirms
**Actors**: Customer, Payment gateway (Fawry, Paymob, or similar Egyptian payment processor)
**Preconditions**: Active order session, sufficient data, network

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Select payment method on checkout screen | Show available options with icons: 💵 الدفع عند الاستلام (COD), 💳 بطاقة ائتمان/خصم (Card), 👛 المحفظة (Wallet), ⭐ نقاط المكافآت (Points). | → 2a/b/c/d |
| 2a | **COD**: Select → Tap "تأكيد" | Show exact change preference toggle: "هل لديك المبلغ المطلوب بالضبط؟" (Do you have exact amount?). Store preference with order. | → 3 |
| 2b | **Card**: Select → Enter/saved card | If saved card: show masked number + expiry. If new: show card number, expiry, CVV fields. Luhn validation on number input. Tap "إضافة البطاقة" (Add Card). | → 4 |
| 2c | **Wallet**: Select → Check balance | Show wallet balance. If sufficient → direct to confirm. If insufficient → "الرصيد غير كافٍ. المتبقي: {amount} EGP" (Insufficient balance. Remaining: {amount} EGP) → option for partial wallet + COD/card. | → 3 or → 2a/b for remainder |
| 2d | **Points**: Select → Check points | Convert points to EGP at defined rate. If insufficient → fallback to other method for remainder. | → 3 |
| 3 | Confirm payment | If COD: skip payment gateway. If Card: redirect to payment SDK (Fawry/Paymob 3DS). If Wallet/Points: deduct balance server-side. | → 5 or [alt 1] |
| 4 | Card OTP/3DS verification | If 3DS: bank redirect for OTP. Handle return URL. | → 5 or [alt 2] |
| 5 | Payment success | Show success animation + checkmark. Sound effect. Navigate to order confirmation (Flow 5 Step 11). | → Done |

**Postconditions**: Payment authorized/submitted. Order moves to CONFIRMED. Wallet balance updated if wallet used. Card saved option offered.

**Alternative Paths**:
- **[alt 1] Payment declined**: Show "تم رفض الدفع. حاول مرة أخرى أو اختر طريقة دفع أخرى" (Payment declined. Try again or choose another method). Options: retry same method, switch method, cancel order. Track decline reason (insufficient funds, bank block, CVV error, etc).
- **[alt 2] CVV/Card validation failed**: Inline error under the failing field. Max 3 attempts per card.
- **[alt 3] Timeout during payment processing**: "انتهت مهلة الدفع. لم يتم خصم أي مبلغ" (Payment timeout. No amount charged). Order remains PENDING for 10 min → if unpaid → cancel.

**Edge Cases**:
- **Network failure mid-payment**: For COD: order placed, payment on delivery. For Card: show "جاري استعادة حالة الدفع..." (Recovering payment status...). Idempotency key prevents double charge. On reconnect → verify status.
- **COD exact change preference**: If user says yes → driver arrives with change pre-calculated. If user says no → driver brings change for 50, 100, 200 EGP notes.
- **Wallet race condition**: Lock wallet balance during order placement. If concurrent deduction occurs → one succeeds, other shows "فشل الدفع من المحفظة بسبب عملية أخرى" (Wallet payment failed due to another transaction).
- **Card saved without consent**: Never save card unless checkbox "حفظ البطاقة للمرة القادمة" (Save card for next time) explicitly checked. PCI compliance: store only token, never full PAN or CVV.

---

## Flow 7: Order Tracking (Customer)

**Goal**: Track live order status and driver location
**Trigger**: User taps "تتبع الطلب" (Track Order) on confirmation screen or order detail
**Actors**: Customer, Driver (location sharing)
**Preconditions**: Order placed and confirmed

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open tracking screen | Load order data. Show vertical timeline with statuses: قيد الانتظار (Pending) → تم التأكيد (Confirmed) → جاري التجهيز (Being Prepared) → في الطريق (Out for Delivery) → تم التوصيل (Delivered). Highlight current status. Show estimated delivery time. | → 2 |
| 2 | Wait for status progression | Push notification at each state change. Auto-update tracking screen via WebSocket/long-polling every 5s. | → 3 |
| 3 | Status: "جاري التجهيز" (Being Prepared) | Show store name, address, and estimated prep time. | → 4 |
| 4 | Status: "في الطريق" (Out for Delivery) | Show live map with driver marker and customer marker. Show polyline route from store to customer. Show driver name, photo, vehicle type, phone button. Show ETA countdown. | → 5 |
| 5 | Driver arrives → "تم التوصيل" (Delivered) | Show "تم توصيل طلبك" (Your order has been delivered). Show rate order prompt (1-5 stars + tags). | → Done |

**Postconditions**: Order marked delivered. Customer prompted to rate.

**Alternative Paths**:
- **[alt 1] Contact driver**: Tap phone icon → system dialer with driver's number (masked via proxy number for privacy). Tap chat icon → in-app chat.
- **[alt 2] Multi Vendor tracking**: If same driver → unified tracking. If different drivers → tabbed view ("الطلب من {store1}", "الطلب من {store2}") with separate timelines and maps.

**Edge Cases**:
- **Driver delayed**: If ETA exceeds original by 15 min → push notification "تأخر التوصيل" (Delivery delayed) with new ETA. Show reason if available (traffic, store delay).
- **Lost connection**: Show last known location with timestamp "آخر تحديث: {time}" (Last updated: {time}). Grey overlay on stale marker. Reconnect when signal returns.
- **Location permissions revoked**: Show fallback: "يجب تفعيل الموقع لتتبع الطلب" (Enable location to track). Show text-based updates only (no map).
- **Order status jumps**: If order goes from Pending directly to Out for Delivery (e.g., store forgot to mark intermediate steps), still render timeline correctly — skip missed steps.
- **Driver cancelled mid-delivery**: Notify customer "تم إلغاء التوصيل. جاري تعيين سائق آخر" (Delivery cancelled. Assigning new driver). Auto-assign new driver. Show updated tracking.

---

## Flow 8: Driver Delivery Flow

**Goal**: Fulfill order from store pickup to customer delivery
**Trigger**: Driver goes online and accepts order
**Actors**: Driver, Store, Customer
**Preconditions**: Driver verified, documents approved, online status

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Toggle "متصل" (Go Online) | Set driver status to AVAILABLE. Start broadcasting location for nearby order matching. | → 2 |
| 2 | Receive incoming order notification: sound + banner | Show order card: store name, items count, distance from driver to store, estimated earnings. Countdown timer (30s) to accept. | → 3a or 3b |
| 3a | Tap "قبول" (Accept) | Lock order to driver. Navigate to store. Show store address + best route. | → 4 |
| 3b | Tap "رفض" (Reject) or timeout | Remove order. Reduce acceptance rate metric. Return to available queue. | → 2 |
| 4 | Tap "بدء التوجيه" (Navigate) | Open turn-by-turn navigation (Google Maps / in-app map). Show estimated arrival at store. | → 5 |
| 5 | Arrive at store → Tap "وصلت" (Arrived) | Notify store: "السائق في المتجر" (Driver at store). Start store prep timer (if order not ready). | → 6 |
| 6 | Confirm pickup: Tap "تأكيد الاستلام" (Confirm Pickup) | Show pickup checklist: verify items count, check for damages. Record timestamp. Notify customer "جاري تجهيز طلبك" (Driver picking up your order). | → 7 |
| 7 | Navigate to customer | Show customer address, best route, ETA. Customer contact buttons: 📞 اتصل (Call), 💬 محادثة (Chat). | → 8 |
| 8 | Arrive at customer location → Tap "وصلت" (Arrived) | Notify customer "السائق وصل" (Driver has arrived). Show waiting timer (5 min). | → 9 |
| 9 | Deliver items to customer | If needed: call customer to confirm location or floor/apartment. | → 10 |
| 10 | **COD**: Collect cash. Show exact change reminder. **Card**: Tap "تأكيد الدفع" (Confirm Payment). **Wallet**: No action (auto-deducted). | Record payment receipt. For COD: optionally capture cash photo as proof. | → 11 |
| 11 | Tap "تم التوصيل" (Delivered) | Update order status to DELIVERED. Release driver for next order. Update wallet with earnings. Show delivery summary: order total, earnings, distance. | → Done |

**Postconditions**: Order delivered. Driver earnings credited. Driver returns to available queue or receives next order.

**Alternative Paths**:
- **[alt 1] Customer not available**: Start 5-min waiting timer. Show "محاولة الاتصال بالعميل" (Attempting to contact customer). After 5 min → "لم يتم الرد" (No response). Option to mark as "فشل التوصيل" (Delivery Failed). Return items to store. Report reason.
- **[alt 2] Wrong address**: Driver contacts customer via call/chat to clarify. If unreachable → follow "Customer not available" flow.
- **[alt 3] Item missing or damaged at pickup**: Tap "الإبلاغ عن مشكلة" (Report Issue). Take photo. Select issue type (نقص/تلف — Missing/Damaged). Complete delivery with remaining items. Issue logged for review.
- **[alt 4] Cash payment — customer doesn't have exact change**: Driver records amount received. Difference settled via driver's wallet (give change to customer → driver balance adjusted by system later).

**Edge Cases**:
- **Store not ready**: Driver waits. If wait exceeds 10 min → driver can "إلغاء الطلب" (Cancel Order) with reason "المتجر لم يجهز الطلب" (Store didn't prepare order). Penalty-free cancellation.
- **Customer cancels mid-delivery**: If driver en route → show notification. Driver returns items to store. Partial compensation for driver's trip (per km).
- **Driver app crash during delivery**: On restart, restore current order state. Continue from last confirmed status.
- **Vehicle breakdown**: Driver taps "مشكلة في التوصيل" (Delivery Issue) → select "عطل في المركبة" (Vehicle breakdown) → system reassigns order to nearby available driver.
- **COD collection dispute**: Driver reports "العميل دفع مبلغ أقل" (Customer paid less). Photo evidence. Support resolves later.

---

## Flow 9: Refund & Return Flow

**Goal**: Process customer refund request
**Trigger**: Customer reports issue with delivered order
**Actors**: Customer, Support agent, Driver, Store
**Preconditions**: Order delivered, within refund timeframe

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Go to Orders → Select order → Tap "الإبلاغ عن مشكلة" (Report Issue) | Show order detail with items. Filter eligible items (within refund window). | → 2 |
| 2 | Select items with issue | Multi-select checkboxes per item. | → 3 |
| 3 | Select issue reason: "تالف" (Damaged), "منتج ناقص" (Missing Item), "منتج خطأ" (Wrong Item), "تأخر التوصيل" (Late Delivery), "جودة سيئة" (Poor Quality) | Show contextual follow-up field based on reason. | → 4 |
| 4 | Enter description (500 char max) + upload photo evidence (max 3 photos) | Validate photo size ≤5MB each. Formats: JPEG, PNG. | → 5 |
| 5 | Choose refund destination: المحفظة (Wallet — instant) أو طريقة الدفع الأصلية (Original method — 1-3 days) | For COD orders: wallet only. For Card: original method recommended. | → 6 |
| 6 | Tap "إرسال الطلب" (Submit) | Create ticket in support system. | → 7 |
| 7 | **Auto-approve path** (if ≤50 EGP): Instant approval. | Process refund. Show success screen: "تمت الموافقة على طلب الاسترداد. سيتم إضافة {amount} إلى محفظتك" (Refund approved. {amount} added to your wallet). | → Done |
| 7b | **Manual review path** (if >50 EGP): Show "طلبك قيد المراجعة. سيتم الرد خلال 24 ساعة" (Request under review. Response within 24 hours). | Ticket assigned to support agent. | → 8 |
| 8 | Support agent reviews: checks photos, may contact store/driver for evidence. | Decision: Approve (full/partial) or Reject (with reason). | → 9 or [alt 1] |
| 9 | Approved → Refund processed. | Notification: "تمت الموافقة على استرداد {amount} EGP" (Refund of {amount} EGP approved). | → Done |

**Postconditions**: Refund issued or ticket escalated. Order marked with refund status.

**Alternative Paths**:
- **[alt 1] Rejected**: Customer gets notification "لم تتم الموافقة على طلب الاسترداد. السبب: {reason}" (Refund request rejected. Reason: {reason}). Options: "الاستئناف" (Appeal) → re-escalate to senior support, or "إغلاق" (Close).
- **[alt 2] Driver/store disputes**: Evidence submitted via dashboard. Support reviews both sides. Resolution communicated to all parties.
- **[alt 3] Physical return**: For certain categories (e.g., damaged electronics), driver may pick up item from customer. System generates return pickup order.

**Edge Cases**:
- **Partial vs full refund**: Customer selects subset of items → partial refund calculated as (item price / order total) × any discounts applied. Full refund = entire order amount + delivery fee.
- **Time limits**: Produce/perishable: 24h from delivery. Packaged goods: 48h. Show countdown in order detail "متبقي {X} ساعة لتقديم طلب استرداد" ({X} hours left to request refund).
- **COD refund**: Always refund to wallet — no reverse cash pick-up. Customer can withdraw wallet balance via bank transfer later.
- **Card refund**: Initiate reverse transaction via payment gateway. Show "سيتم إرجاع المبلغ خلال 1-3 أيام عمل" (Amount will be returned within 1-3 business days).
- **Multi Vendor — one store's items only**: Refund applies only to items from that store. Other store's order unchanged.
- **Wallet already used to pay**: Refund returns to wallet regardless of original method — avoid negative wallet.
- **Promo code applied to original order**: Refund amount is proportional (item price minus promo discount share).

---

## Flow 10: Wallet Flow

**Goal**: Manage digital wallet balance
**Trigger**: User taps "المحفظة" (Wallet) from profile or payment selection
**Actors**: Customer
**Preconditions**: User authenticated

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open Wallet screen | Show balance prominently: "الرصيد الحالي" (Current Balance): {amount} EGP. Show action buttons: إيداع (Top Up), تحويل (Transfer — future). Show recent transactions (last 5). | → 2 or → 4 |
| 2 | Tap "إيداع" (Top Up) | Show predefined amounts: 50, 100, 200, 500, 1000 EGP. Plus custom amount field (min 10, max 5000 EGP). | → 3 |
| 3 | Select amount → Choose payment method (Card, Fawry) → Tap "تأكيد" | Process payment. On success: show "+{amount} EGP" animation. Update balance. Add transaction to history. | → Done |
| 4 | Tap "كشف الحساب" (Statement) | Show full transaction history with filters: last 7 days, last 30 days, custom date range. Types: إيداع (Deposit), استرداد (Refund), مكافأة (Reward), دفع (Payment), خصم (Deduction). | → 5 |
| 5 | Tap any transaction | Show transaction detail: date, type, amount, reference ID, related order number (if applicable). | → Done |

**Postconditions**: Balance updated. Transaction recorded.

**Alternative Paths**:
- **[alt 1] Pay with wallet at checkout**: If wallet balance > order total → auto-select wallet. If partial → prompt for remainder.
- **[alt 2] Earn money**: Notifications on referral reward ("+{amount} EGP مكافأة إحالة"), cashback ("+{amount} EGP كاش باك من طلب #{order}").

**Edge Cases**:
- **Negative balance**: Never allow wallet to go negative. If refund processed after wallet payment, credit normal. If system error causes negative → immediate admin alert + auto-correction.
- **Concurrent transactions**: Optimistic locking on balance. If two transactions hit simultaneously → second gets "فشلت المعاملة بسبب التزامن. حاول مرة أخرى" (Transaction failed due to concurrency. Try again).
- **Wallet freeze**: If suspicious activity detected → wallet frozen. Show "المحفظة مجمدة. تواصل مع الدعم الفني" (Wallet frozen. Contact support). All wallet actions blocked except viewing history.
- **Withdrawal**: Future feature. Show "قريباً" (Coming Soon) for bank transfer/instapay withdrawal.
- **Zero balance state**: Show "رصيدك 0 EGP. أضف أموالاً للدفع بسرعة" (Your balance is 0 EGP. Add money for faster checkout) with prominent top-up CTA.

---

## Flow 11: Coupon & Promo Redemption

**Goal**: Apply promotional discount to order
**Trigger**: User navigates to coupons screen or enters code at checkout
**Actors**: Customer
**Preconditions**: Active session, promo code exists, order meets criteria

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1a | Checkout screen → Tap "أضف كود خصم" (Add Promo Code) | Show text input for promo code. Show available coupons list below. | → 3 |
| 1b | Profile → "الكوبونات" (Coupons) screen | Fetch customer-specific and public coupons. Show: code, description, discount type, expiry date, usage status. | → 2 |
| 2 | Tap coupon to copy code → Go to checkout → Paste code | Auto-redirect to checkout with code pre-filled. | → 3 |
| 3 | Enter/paste promo code → Tap "تطبيق" (Apply) | Validate on server: not expired, min order met, first-time user check, store-specific, category-specific, usage limit not exceeded. | → 4 or [alt] |
| 4 | Coupon valid → Discount applied | Show discount line in order summary: "-{amount} EGP (خصم)". Update grand total. Update coupon as "used" in user profile. | → Done |

**Postconditions**: Discount reflected in order total. Coupon marked as used/consumed.

**Alternative Paths**:
- **[alt 1] Invalid/expired coupon**: Inline error. "الكود غير صالح أو منتهي الصلاحية" (Invalid or expired code). Keep input field with ability to edit.
- **[alt 2] Min order not met**: "الحد الأدنى للطلب {min} EGP لاستخدام هذا الكود. أضف {diff} EGP أخرى" (Minimum order {min} EGP to use this code. Add {diff} EGP more).
- **[alt 3] First-time user only**: If user has placed orders before → "هذا الكود للمستخدمين الجدد فقط" (This code is for new users only).
- **[alt 4] Store/category mismatch**: "هذا الكود غير صالح لهذا المتجر/القسم" (This code is not valid for this store/category).
- **[alt 5] Coupon removed from cart**: User changes items or store → coupon revalidated. If no longer valid → show warning with option to remove coupon.

**Edge Cases**:
- **Multiple coupons — not stackable**: Only one active coupon per order. If user enters second code → "يمكنك استخدام كود خصم واحد فقط لكل طلب" (Only one promo code per order). Show existing coupon with "إزالة" (Remove) option.
- **Coupon expired while in cart**: Real-time expiry check. If coupon in cart expires → auto-remove. Toast "انتهت صلاحية الكوبون. تم إزالته من الطلب" (Coupon expired. Removed from order).
- **Coupon for different store**: User has coupon for Store A but cart has Store B items. "الكود صالح لمتجر {store}" (Code valid for {store}).
- **Minimum order after coupon**: Use pre-discount total for min order validation.
- **Percentage discount cap**: Some percentage coupons have max discount cap. Show "الخصم الأقصى {cap} EGP" (Max discount {cap} EGP) in coupon detail.
- **Free delivery coupon**: If applied, set delivery fee line to 0.00 EGP. Stackable with other codes? No — same as other promos.
- **Buy X Get Y**: Applied at checkout. If only 1 of "Buy 2" requirement → "تحتاج {X} من {product} للحصول على العرض" (Need {X} of {product} for this offer).

---

## Flow 12: Referral Program Flow

**Goal**: Refer friends and earn rewards
**Trigger**: User taps "الإحالات" (Referrals) from profile menu
**Actors**: Referring customer, Referred friend
**Preconditions**: User authenticated, referral program active

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open Referrals screen | Show referral code (e.g., "SHRBX-{username}") and share link. Show reward amounts: referrer gets {X} EGP, friend gets {Y} EGP on first order. Show progress: "لقد أحضرت {N} أصدقاء. كسبت {total} EGP". | → 2 |
| 2 | Tap "شارك الآن" (Share Now) | Open native share sheet. Options: واتساب (WhatsApp), رسائل نصية (SMS), فيسبوك (Facebook), تويتر (Twitter), نسخ الرابط (Copy Link). | → 3 |
| 3 | Friend receives link → taps to register | Link contains referral code as query param. Pre-fill referral code on registration (Flow 1). | → 4 |
| 4 | Friend completes first order (min {X} EGP) | System verifies referral: check IP/device not same as referrer, check order qualifies. | → 5 |
| 5 | Rewards dispatched | Referrer gets {X} EGP wallet credit. Friend gets {Y} EGP first-order discount. Push notification to referrer: "تهانينا! {friend name} قام بأول طلب. تم إضافة {X} EGP إلى محفظتك" (Congratulations! {friend} placed first order. {X} EGP added to wallet). | → Done |

**Postconditions**: Rewards credited. Referral count incremented. Friend discount applied to first order.

**Alternative Paths**:
- **[alt 1] Friend registers but doesn't order**: No reward triggered. Referral screen shows "بانتظار أول طلب" (Awaiting first order) status.
- **[alt 2] Friend already had account**: "هذا المستخدم مسجل بالفعل" (This user is already registered). Referral link invalid. Show notification to referrer.

**Edge Cases**:
- **Self-referral prevention**: Check IP address, device fingerprint, phone number against referrer. Block if match: "لا يمكنك إحالة نفسك" (You cannot refer yourself). Referral link invalidated.
- **Referral rewards cap**: Max {50} referrals per user per month. After cap → "لقد وصلت للحد الأقصى من الإحالات هذا الشهر" (You've reached the referral limit this month). Resets monthly.
- **Expired referral links**: Links valid for 30 days from generation. After expiry → friend sees "رابط الإحالة منتهي الصلاحية" (Referral link expired). Friend can still register but no reward.
- **Fraud detection**: Multiple referrals from same IP → flagged for manual review. Rewards suspended during review.
- **Referrer account deleted**: Pending referral rewards forfeited. Already credited rewards remain in wallet.
- **Platform restriction**: Referral only available in Egypt (geo-IP check on link open).

---

## Flow 13: Store Management (Store Dashboard)

**Goal**: Manage store operations, products, and orders
**Trigger**: Store owner/manager logs into dashboard (web or app)
**Actors**: Store manager, Staff (order preparers — sub-accounts)
**Preconditions**: Store registered, verified, account active

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Login with store credentials | Show dashboard: cards for today's orders count, revenue (today), active customers, low-stock alerts. Real-time order notifications with sound. | → 2 |
| 2 | Tap "الطلبات" (Orders) tab | Show order queue divided: جديد (New), قيد التحضير (Preparing), جاهز (Ready), تم التوصيل (Delivered), ملغي (Cancelled). Each order shows: order number, item count, total, time elapsed, customer name. | → 3 |
| 3 | Tap new order → Review items → Tap "قبول" (Accept) or "رفض" (Reject) | Accept: move to "قيد التحضير". Notify customer "جاري تجهيز طلبك" (Preparing your order). Reject: prompt for reason (منتج غير متوفر — Out of stock, المتجر مغلق — Store closed). Notify customer. | → 4a or [alt] |
| 4a | Tap "جاهز" (Ready) | Mark as ready for pickup. Notify system to assign driver or notify waiting driver. | → 5 |
| 4b | Tap "تم التسليم للسائق" (Handed to Driver) | Driver confirms pickup (Flow 8). Notify customer "الطلب في الطريق إليك" (Order on its way). | → 6 |
| 5 | Tap "المنتجات" (Products) tab | Show product list with search/filter. Each product: image, name, category, price, stock quantity, status (نشط/معطل — Active/Disabled). | → 7 |
| 6 | Tap "إضافة منتج" (Add Product) | Show form: اسم المنتج (Product name — Arabic), الاسم بالانجليزية (English name — optional), الوصف (Description), الفئة (Category), السعر (Price), الوحدة (Unit — كجم/قطعة/حبة/لتر), المخزون (Stock count — enable/disable stock tracking), الصورة (Image upload — max 5), إصدارات (Variations — different sizes/weights with separate prices and stock). | → 7 |
| 7 | Fill form → Tap "حفظ" (Save) | Validate fields. Create product. Show in product list. If stock tracking off → infinite stock (for made-to-order items). | → Done |
| 8 | Tap "المخزون" (Inventory) tab | Show stock counts. Color-coded: green (normal), yellow (low stock — <20% threshold), red (out of stock). Tap product → quick stock update. | → 9 |
| 9 | Tap "العروض" (Discounts) tab | Create time-limited offers: select products, discount % or fixed amount, start/end date/time, max quantity per customer. Activate/deactivate. | → Done |

**Postconditions**: Store operations updated. Products/modifiers saved. Orders processed.

**Alternative Paths**:
- **[alt 1] Staff sub-accounts**: Manager creates staff accounts with limited permissions (order prep only, no financial data).
- **[alt 2] Bulk operations**: Import products via CSV/Excel template. Export current inventory.

**Edge Cases**:
- **Out of stock auto-removal**: When stock reaches 0 → product auto-disabled. Notification sent to manager: "تم إخفاء {product} تلقائياً بسبب نفاد المخزون" ({product} auto-hidden due to out of stock).
- **Duplicate products across categories**: System warns if product name + variation is duplicated in multiple categories. Allow if intended (e.g., same water bottles in "مشروبات" and "عروض").
- **Bulk SKU management**: CSV upload/export for inventory. Validate SKU uniqueness.
- **Store hours**: Configure open/close times. Orders outside hours auto-rejected with "المتجر مغلق" (Store closed). Can override for holidays.
- **Order acceptance timeout**: Incoming order auto-rejected if not accepted within 3 min. Customer notified "المتجر لم يستجب. تم إلغاء الطلب" (Store didn't respond. Order cancelled).

---

## Flow 14: Admin Management Flow

**Goal**: Administer entire platform — stores, drivers, customers, config
**Trigger**: Admin logs into admin dashboard (web only)
**Actors**: System admin, Super admin
**Preconditions**: Admin credentials, authorized IP/2FA

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Login with admin credentials + 2FA (TOTP or SMS) | Show main dashboard: KPIs — إجمالي الطلبات (Total Orders), المتاجر النشطة (Active Stores), السائقون النشطون (Active Drivers), الإيرادات (Revenue), النمو (Growth %). Date range picker. | → 2 |
| 2 | Tap "المتاجر" (Stores) tab | Show store table: name, owner, status (نشط/معلق/موقوف — Active/Pending/Suspended), commission rate, total orders, rating. Search/filter by status. | → 3 |
| 3 | Tap store → View detail | Show: store info, performance charts (orders/day, revenue), products count, customer ratings, commission earned. Actions: تعديل العمولة (Edit Commission), إيقاف (Suspend), حذف (Delete), الموافقة على التسجيل (Approve Registration). | → 4 |
| 4 | Tap "السائقون" (Drivers) tab | Show driver table: name, phone, vehicle type, status (متصل/غير متصل/معلق — Online/Offline/Suspended), rating, earnings today, completion rate. Tap to view documents (license, vehicle registration, ID). Actions: اعتماد المستندات (Approve Documents), إيقاف (Suspend). | → 5 |
| 5 | Tap "المستخدمون" (Users) tab | Show customer table with search. Tap user → view order history, complaint history, wallet balance, account status. Actions: إصدار دعم (Issue Support), إلغاء تجميد المحفظة (Unfreeze Wallet). | → 6 |
| 6 | Tap "الإعدادات" (Settings) → "ميزات المنصة" (Feature Flags) | Toggle Single Store ↔ Multi Vendor mode. Toggle features: الإحالات (Referrals), برنامج الولاء (Loyalty Program), الدفع عند الاستلام (COD), etc. | → 7 |
| 7 | Tap "العمولات" (Commissions) | Set base commission rate (%). Category-specific rates: خضروات — 5%, لحوم — 8%, ألبان — 7%. Promotional rates for new stores (first 3 months at 3%). | → 8 |
| 8 | Tap "المحتوى" (Content) → "اللافتات" (Banners) | Upload/edit home screen banner images. Set target link (store/category/promotion). Set date range. Reorder banners. | → 9 |
| 9 | Review/respond to escalated support tickets | Tickets flagged as "مستعجل" (Urgent) appear first. Assign to support agents. Track SLA (response within 1h for urgent, 24h for normal). | → Done |

**Postconditions**: Administrative actions applied. Notifications sent to affected parties.

**Alternative Paths**:
- **[alt 1] Store violates terms**: Admin sees violation report (customer complaints, fake products, late delivery rate > 20%). Action: إصدار إنذار (Issue Warning), تعليق مؤقت (Temporary Suspension — 7 days), حذف دائم (Permanent Removal).
- **[alt 2] Driver fraud**: Report of fake deliveries, order theft, or GPS spoofing. Immediate deactivation. Case escalated to legal/compliance.
- **[alt 3] System-wide announcement**: Create notification visible to all customers / stores / drivers (e.g., "تحديث التطبيق — يرجى التحديث لأحدث إصدار"). Target by platform role.

**Edge Cases**:
- **Store suspension — active orders**: When suspending store, handle active orders: allow current orders to complete, prevent new ones. Show "سيتم إيقاف المتجر بعد إنهاء الطلبات الحالية" (Store will be suspended after completing current orders).
- **Driver deactivation mid-delivery**: System reassigns order to nearest available driver. Notify customer "تم تغيير السائق" (Driver has been changed).
- **Commission recalculation**: If commission rate changed mid-period, prorate for current billing cycle.
- **Backup admin access**: At least 2 super admins with full access. Recovery procedure if one is unavailable.
- **Audit log**: Every admin action logged (who did what, when, IP address). Exportable.

---

## Flow 15: Support Request Flow

**Goal**: Resolve user issues via support system
**Trigger**: User taps "الدعم" (Support) from profile, order issue, or driver app
**Actors**: Customer/Driver/Store, Chat bot, Support agent, Admin
**Preconditions**: Authenticated user

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open Support from any point of entry | Context-aware: if opened from order issue, pre-select order. If from profile, start fresh. Show FAQ categories: الطلبات (Orders), الدفع (Payment), التوصيل (Delivery), الحساب (Account). | → 2 or [alt 1] |
| 2 | Select category or type question | Chat bot (rule-based) responds with relevant FAQ. If question resolved → offer "هل تم حل مشكلتك؟" (Was your issue resolved?). If yes → Done. If no → escalate. | → 3 or Done |
| 3 | Request live agent | Queue user for next available agent. Show queue position: "رقمك في الانتظار: {N}" (Your position in queue: {N}). Estimated wait time. | → 4 |
| 4 | Agent joins chat | Show agent name. Previous conversation context preserved (order number, screenshots, issue type pre-filled). | → 5 |
| 5 | Agent reviews and provides resolution | Options: إصدار استرداد (Issue Refund), التواصل مع المتجر (Contact Store), التواصل مع السائق (Contact Driver), تصعيد (Escalate). | → 6 or Done |
| 6 | Resolution accepted → Tap "تم الحل" (Resolved) | Close ticket. Send satisfaction survey: "قم بتقييم تجربة الدعم" (Rate your support experience). | → Done |

**Postconditions**: Ticket resolved or escalated. Satisfaction survey submitted.

**Alternative Paths**:
- **[alt 1] Driver support**: Dedicated options: مشكلة في التطبيق (App Issue), مشكلة في الطلب (Order Issue), استفسار عن الأرباح (Earnings Inquiry), مشكلة في المركبة (Vehicle Issue). Same triage flow.
- **[alt 2] Store support**: Prioritized tickets. "عاجل" (Urgent): التطبيق لا يعمل (App Not Working), مشكلة في الدفع (Payment Issue). "عادي" (Normal): طلب ميزة (Feature Request), استفسار (Inquiry). SLA: urgent → 30 min, normal → 4h.
- **[alt 3] Phone support**: Tap "اتصل بنا" (Call Us) → in-app VoIP or system dialer to support hotline.
- **[alt 4] Admin support view**: Dashboard with ticket queue. Filters: open, in-progress, resolved, escalated. Response time tracking. Satisfaction score per agent.

**Edge Cases**:
- **Connection drops mid-chat**: Chat messages saved locally. On reconnect → "تم إعادة الاتصال. هل ترغب في متابعة المحادثة؟" (Reconnected. Continue conversation?). Full chat history restored.
- **Unsatisfied resolution**: If user rates 1-2 stars → automatic escalation to senior agent. "سيقوم مشرف بالتواصل معك خلال 24 ساعة" (A supervisor will contact you within 24 hours).
- **Abusive language**: Auto-detect in chat. Warning to user. If repeated → chat closed. Report to admin.
- **Chat bot can't resolve**: After 3 failed bot suggestions → auto-escalate to live agent with full context.
- **Same issue — multiple orders**: Agent can view all related orders. Batch resolution if issue is systemic.

---

## Flow 16: Multi Vendor Mode — Cross-Store Order

**Goal**: Order from multiple stores in a single checkout session
**Trigger**: Customer adds items from two or more different stores
**Actors**: Customer, Store A, Store B, Driver(s)
**Preconditions**: Multi Vendor mode enabled, stores within delivery zone

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Add product from Store A → Continue browsing → Add product from Store B | Cart badge shows total items. Cart groups items by store with store header. | → 2 |
| 2 | Open cart | View: Store A section (items, min order, delivery fee) → Store B section (items, min order, delivery fee). Show warnings if minimum order not met per store. | → 3 |
| 3 | Adjust quantities per store | Each store group independently. Filters on cart: "جميع المتاجر" (All Stores), Store A only, Store B only. | → 4 |
| 4 | Tap "متابعة" (Proceed) | Show checkout screen with store tabs. Address selection applies to all stores (single delivery address). | → 5 |
| 5 | Select delivery time slot | System checks: can a single driver service both stores? If stores within 2km → combined option available. If far → separate time slots. | → 6 |
| 6 | Choose order mode | Option A: "طلب واحد — سائق واحد" (Single Order — One Driver) if feasible. Option B: "طلبات منفصلة" (Separate Orders). | → 7 |
| 7a | **Combined (1 driver)**: System creates 1 parent order, 2 sub-orders. | Store A gets sub-order for their items. Store B gets sub-order. Driver picks up from both stores on optimized route. Tracking unified. | → 8 |
| 7b | **Separate**: System creates 2 independent orders. | Each order tracked separately. Different drivers possible. Different ETAs. | → 8 |
| 8 | Place order(s) | Order confirmation. Tracking per order or unified per choice. | → Done |

**Postconditions**: Sub-orders created per store. Drivers assigned based on order mode. Customer sees appropriate tracking.

**Alternative Paths**:
- **[alt 1] Only one store's items available**: If Store B items are OOS, customer can remove and proceed with Store A only.
- **[alt 2] Customer adds third store**: Same pattern extends. Each additional store = new group.

**Edge Cases**:
- **One store cancels → other proceeds**: Store B cancels → "تم إلغاء الطلب من {store B}" (Order from {store B} cancelled). Store A order continues normally. Delivery fee for cancelled store refunded.
- **Mixed delivery fees**: Each store has own fee. Total delivery = sum of individual fees (no bundling discount unless combined order).
- **Mixed delivery times**: Different stores have different prep times. ETA = max(prep time Store A, prep time Store B) + transit time.
- **Combined driver — store far apart**: System evaluates distance matrix. If >3km between stores → combined not available. Show explanation "المتاجر بعيدة جداً عن بعضها — سيتم تقديم طلبات منفصلة" (Stores are too far apart — separate orders will be placed).
- **Customer wants separate addresses per store**: Not supported in MVP. All items delivered to single address. Future enhancement.

---

## Flow 17: New User Onboarding Flow

**Goal**: Introduce new users to the app and guide through first-time setup
**Trigger**: App first launch after install (or after logout + reinstall)
**Actors**: Unregistered/new customer
**Preconditions**: App freshly installed, no existing session data

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | App launches | Splash screen with logo + brand animation (2 seconds). | → 2 |
| 2 | View onboarding carousel | 4 swipeable slides with illustrations + copy. Slide 1: "مرحباً بك في شبرا إكسبرس" (Welcome to Shubra Express) — fresh groceries from local stores. Slide 2: "منتجات طازجة يومياً" (Fresh Products Daily) — direct from Shubra El Kheima markets. Slide 3: "توصيل سريع لباب البيت" (Fast Delivery to Your Door) — delivery in under 60 min. Slide 4: "جودة وثقة" (Quality & Trust) — quality guaranteed, easy returns. | → 3 |
| 3 | Swipe through or tap "تخطي" (Skip) | Progress dots indicator. Last slide shows "إنشاء حساب" (Create Account) and "تسجيل الدخول" (Login) buttons. | → 4 or [alt 1] |
| 4 | Tap "إنشاء حساب" (Create Account) | Navigate to Registration (Flow 1). | → Flow 1 |
| 5 | After registration success → First-time Home entry | Show progressive feature hints (tooltip overlays on first visit to each section): "تصفح المتاجر القريبة منك" (Browse stores near you), "أضف المنتجات إلى السلة" (Add products to cart), "تتبع طلبك مباشرة" (Track your order live). Hints shown once, dismissible. | → 6 |
| 6 | Tap "تسوق الآن" or home interaction | Continue to Home. Onboarding complete. | → Done |

**Postconditions**: Onboarding seen/completed. User registered or logged in. Feature hints set for first-use triggers.

**Alternative Paths**:
- **[alt 1] Skip onboarding**: "تخطي" (Skip) button on any carousel slide → go directly to Registration/Login screen. Onboarding can be replayed from Profile → "عن التطبيق" → "جولة تعريفية" (App Tour).
- **[alt 2] Language selection at start**: If system language is English → show bilingual onboarding (Arabic text + English subtitle). Language selection embedded as first step of registration (Flow 1), not onboarding.

**Edge Cases**:
- **User reinstalls app**: If user was previously registered, skip onboarding. Show login screen (Flow 2) after splash.
- **Slow app store download**: Onboarding assets (carousel images) bundled with app — no network dependency for first launch.
- **Accessibility**: Onboarding supports screen reader (TalkBack). All images have alt text in Arabic.
- **Progressive hints not shown if user skipped registration**: If user is not logged in, hints suppressed. Register first → hints queue on first home visit.
- **Onboarding shown only once**: After completion, carousel not shown again unless user manually replays from settings.

---

## Flow 18: Order History & Reorder Flow

**Goal**: View past orders and quickly reorder
**Trigger**: User taps "الطلبات" (Orders) tab in bottom navigation
**Actors**: Customer
**Preconditions**: User logged in, has placed at least one order

| Step | User Action | System Response | Next |
|------|-------------|-----------------|------|
| 1 | Open Orders tab | Show order list sorted by date (newest first). Each item: order number, store name, date, total, status badge (تم التوصيل — Delivered, ملغي — Cancelled, قيد التوصيل — Out for delivery). Show last 20 orders with pagination ("عرض المزيد" — Show More). | → 2 |
| 2 | Tap order card | Show order detail screen: items list with prices, delivery charge, promo discount applied, grand total. Delivery address. Timeline of status changes with timestamps. Payment method used. | → 3 or → 4 |
| 3 | Tap "تقييم الطلب" (Rate Order) | Show rating (1-5 stars). After tapping stars, show quick tags: "توصيل سريع" (Fast Delivery), "جودة ممتازة" (Excellent Quality), "تغليف جيد" (Good Packaging), "المنتج تالف" (Damaged Product), "توصيل متأخر" (Late Delivery), OR text input. | → Done |
| 4 | Tap "إعادة الطلب" (Reorder) | System fetches all items from previous order. For each item: check if in stock at same store. Create new cart with pre-filled quantities. | → 5 |
| 5 | Review reorder cart | Show items added. If any items OOS: "للأسف، {product} غير متوفر حالياً" (Sorry, {product} currently unavailable). Show suggested substitutes from same store. OOS items listed below with "بحث عن بديل" (Find Substitute) button. | → 6 |
| 6 | Confirm cart → Proceed to checkout (Flow 5) | Normal checkout flow. Minimum order re-validated. If reorder minus OOS items is below minimum, warn user. | → Flow 5 |

**Postconditions**: Order rated or reorder cart created.

**Alternative Paths**:
- **[alt 1] Empty history (no orders yet)**: Show "لم تقم بأي طلب بعد" (You haven't placed any orders yet). CTA: "تسوق الآن" (Shop Now) → Home.
- **[alt 2] Reorder with different store**: If original store is closed, show "المتجر مغلق حالياً. هل تريد إعادة الطلب من متجر آخر؟" (Store is closed. Reorder from another store?). Show similar stores with same items.

**Edge Cases**:
- **Reorder — item price changed**: Show in cart notice: "تغير سعر {product} من {old price} إلى {new price}" (Price of {product} changed from {old} to {new}). Updated in cart.
- **Reorder — item no longer sold**: Show "لم يعد هذا المنتج متاحاً في هذا المتجر" (This product is no longer available at this store). Remove from cart list.
- **Reorder — store closed**: Show "المتجر {store} مغلق. لا يمكن إعادة الطلب حالياً" ({store} is closed. Cannot reorder now). Offer to save order as draft for later.
- **Reorder — multiple stores**: For Multi Vendor orders, re-create grouped cart per store. Apply same stock checks per store.
- **Order rating — edit**: User can change rating/tags within 7 days. New rating replaces old. Average recalculated.

---

## Section: Design Implications from User Flows

### 1. Loading State Criticality
Every async operation (stores fetch, product images, OTP send, order placement, payment processing) needs skeleton screens — not spinners. Cartesian coordinate: shimmer placeholders matching actual card layouts. Never show blank white/black screens during transition.

### 2. Graceful Error Recovery
Network failures must never destroy user input. Save cart to local storage + sync to server on reconnect. Payment retry must be idempotent. Form data (address, review text) auto-saves as draft. Toast-based error messages with action buttons, not modal dialogs that block.

### 3. RTL Mirroring
- Form fields: labels right-aligned, inputs left-to-right for numbers/passwords only.
- Progress indicators (order timeline, steps): reverse direction. Step 1 on right, progress leftward.
- Map direction arrows: reverse for RTL but actual GPS route direction unchanged.
- Carousel/swipe: natural RTL swipe direction for onboarding.
- Checkout stepper: right-to-left flow.
- Animations: slide-in from right for page transitions.

### 4. COD Workflow Depth
- Pre-checkout: exact change toggle with UI for displaying denominations needed.
- Post-delivery: digital receipt capture (camera) as proof of cash collection.
- Driver app: cash counting screen with amount entry + photo attachment.
- Reconciliation: driver daily settlement vs system-recorded COD amounts.

### 5. Multi Vendor Complexity
- Cart state management across stores: grouped display, per-store min order validation, per-store delivery fee.
- Checkout: "combine or separate" decision screen with driver feasibility check (distance matrix between stores).
- Tracking: unified map with multi-stop route vs separate per-store tracking tabs.
- Cancellation: independent per-store with no cross-impact on other sub-orders.

### 6. OTP Auto-Read & Fallback
- Android: SMS Retriever API for auto-read OTP without SMS permissions.
- iOS: Auto-fill from Messages.
- Fallback: manual 6-digit input with numeric keypad.
- Voice OTP fallback for users who don't receive SMS.
- 60s resend cooldown with visual countdown.

### 7. Egyptian Address Format
- Structured form: المحافظة (Governorate) → المنطقة (District) → الشارع (Street) → رقم المبنى (Building No.) → الطابق (Floor) → الشقة (Apartment/Flat) → معلم بارز (Landmark).
- Autocomplete for governorate and district from predefined list (القاهرة, الجيزة, القليوبية with sub-districts).
- Landmark field: free text, common Egyptian landmarks included as suggestions (مسجد, مستشفى, مدرسة, محطة مترو).
- Map pin: optional but encouraged. Reverse-geocode to fill form fields.

### 8. Permission Strategy
- **Location** (requested at registration): needed for store proximity, delivery address, driver tracking. Rationale shown in dialog. Graceful degradation if denied.
- **Camera** (requested on demand): receipt capture, profile photo, product photos (store dashboard). Request when user taps camera button.
- **Notifications** (requested after first order): order status updates, promo messages. Offer skip with "قد تفوتك تحديثات الطلب" (You might miss order updates).
- **Phone** (call): driver-customer contact via proxy number. No phone permission needed for VoIP/in-app calling.
- **Storage**: photo uploads — use scoped storage on Android 10+, photo picker API.

---

## Deliverables
- [x] 18 complete user flows documented
- [x] Design implications extracted
- [ ] Flow diagrams (for Figma/visual reference — mark as pending)

## Review Checklist
- [x] Every flow covers main path + alternatives + edge cases
- [x] Flows span all 4 platforms (customer, driver, store, admin)
- [x] Single Store and Multi Vendor variations covered
- [x] RTL/Arabic considerations documented
- [x] Edge cases include error, empty, and boundary states
