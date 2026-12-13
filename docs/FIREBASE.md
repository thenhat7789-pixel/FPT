# Hướng dẫn chuyển sang Firebase

Tài liệu này mô tả cách thay lớp lưu trữ cục bộ (Hive) bằng Firebase mà **không phải
viết lại giao diện**. Toàn bộ nghiệp vụ hiện nằm trong `lib/data/store.dart` và chỉ
giao tiếp với `Storage`; phần UI chỉ gọi các phương thức của `Store`.

---

## 1. Kiến trúc mục tiêu

```
UI (pages, widgets)
        │  gọi phương thức
        ▼
Store (ChangeNotifier)  ──►  Repository interface
                                   │
                    ┌──────────────┴──────────────┐
                    ▼                             ▼
            LocalRepository                 FirestoreRepository
         (Hive, demo offline)          (Firestore + Cloud Functions)
```

Gợi ý: tách `Store` hiện tại thành `Store` (giữ API) + `AppRepository` trừu tượng.
`Store` chỉ còn nhiệm vụ cache danh sách, gọi repository và `notifyListeners()`.

```dart
abstract class AppRepository {
  Future<List<PackageItem>> fetchPackages();
  Future<List<Order>> fetchOrders();
  Future<List<Ticket>> fetchTickets();

  Future<Order> createOrder({
    required PackageItem package,
    required String customerName,
    required String phone,
    required String address,
    required String ward,
    required DateTime appointmentDate,
    required String slot,
    String note,
    double? latitude,
    double? longitude,
  });

  Future<void> updateOrderStatus(String code, OrderStatus status, {String note});
  Future<void> assignOrder(String code, String? staffId);
  Future<void> updateTicketStatus(String code, TicketStatus status, {String note});
  Future<void> assignTicket(String code, String? staffId);
  Future<void> upsertPackage(PackageItem package);
  Future<void> deletePackage(String id);

  Future<Order?> lookupOrder(String code, String last4);
  Future<Ticket?> lookupTicket(String code, String last4);
}
```

`LocalRepository` = phần logic đang có trong `Store` + `Storage`.
`FirestoreRepository` = implement bên dưới.

---

## 2. Cài đặt

```bash
flutter pub add firebase_core firebase_auth cloud_firestore cloud_functions
dart pub global activate flutterfire_cli
flutterfire configure          # sinh lib/firebase_options.dart
```

`lib/main.dart`:

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

Bật trong Firebase Console:

- **Authentication** → Email/Password (tài khoản nhân viên) và **Anonymous** (khách tra cứu).
- **Firestore Database** (production mode).
- **Cloud Functions** (Node.js 20).
- **App Check** (reCAPTCHA v3 cho web) để hạn chế spam biểu mẫu.

---

## 3. Mô hình dữ liệu Firestore

### `packages/{packageId}` — bảng giá

| Trường | Kiểu | Ghi chú |
| --- | --- | --- |
| `name` | string | `Internet Giga` |
| `type` | string | `internet` / `combo` / `business` / `camera` |
| `price` | number | đơn vị đồng |
| `originalPrice` | number? | giá gạch |
| `speed`, `channels`, `device` | string | mô tả ngắn |
| `perks` | array\<string\> | quyền lợi |
| `note` | string | ghi chú hiển thị |
| `popular` | bool | gói nổi bật |
| `active` | bool | hiển thị cho khách |
| `sort` | number | thứ tự |
| `updatedAt` | timestamp | |

### `orders/{code}` — đơn lắp đặt (id = mã `LH-YYMM-####`)

| Trường | Kiểu | Ghi chú |
| --- | --- | --- |
| `packageId`, `packageName`, `price` | string / string / number | lưu tên & giá tại thời điểm đặt |
| `customerName`, `phone` | string | |
| `address`, `ward` | string | |
| `location` | geopoint? | tọa độ khách ghim (`latitude`/`longitude`), null nếu khách không ghim |
| `appointmentDate` | timestamp | |
| `slot` | string | khung giờ hẹn |
| `note` | string | ghi chú của khách |
| `status` | string | `moi`, `daLienHe`, `daHen`, `dangLap`, `hoanThanh`, `huy` |
| `assignedTo` | string? | uid nhân viên |
| `timeline` | array\<map\> | `{label, note, at, by}` |
| `createdAt`, `updatedAt` | timestamp | |
| `phoneLast4` | string | **chỉ để tra cứu**, không trả về client |

### `tickets/{code}` — phiếu báo hỏng (id = mã `BH-YYMM-####`)

`customerName`, `phone`, `phoneLast4`, `address`, `category`
(`matMang`/`chamMang`/`truyenHinh`/`camera`/`khac`), `description`, `location`
(`geopoint?` — tọa độ khách ghim), `status` (`moi`/`dangXuLy`/`daXong`),
`assignedTo`, `timeline`, `createdAt`, `updatedAt`.

> Gợi ý chuyển đổi: khi map `Order`/`Ticket` sang Firestore, gộp `latitude`/`longitude`
> thành một `GeoPoint` để dùng được truy vấn địa lý (`geohash`, `nearby`); khi đọc về
> model cục bộ thì tách lại thành hai số thực như hiện tại.

### `staff/{uid}` — nhân viên

`name`, `username`, `role` (`admin`/`technician`), `phone`, `area`, `active`.
**Không lưu mật khẩu** — mật khẩu do Firebase Auth quản lý; phân quyền qua custom claim.

### `settings/counters` — cấp số thứ tự

```json
{ "orderSeq": 5, "ticketSeq": 3, "month": "2612" }
```

Dùng transaction để tăng số và reset khi sang tháng mới.

---

## 4. Sinh mã đơn / phiếu an toàn

Không dùng `DateTime.now()` ở client để sinh mã vì hai người có thể trùng số. Dùng
Cloud Function hoặc transaction:

```js
// functions/index.js
const functions = require('firebase-functions/v2');
const admin = require('firebase-admin');
admin.initializeApp();
const db = admin.firestore();

function buildCode(prefix, month, sequence) {
  return `${prefix}-${month}-${String(sequence).padStart(4, '0')}`;
}

exports.createOrder = functions.https.onCall(async (request) => {
  const data = request.data || {};
  // ... kiểm tra dữ liệu (tên, phone, address, appointment...)

  const now = new Date();
  const month = `${String(now.getFullYear() % 100).padStart(2, '0')}${String(
    now.getMonth() + 1
  ).padStart(2, '0')}`;

  const code = await db.runTransaction(async (tx) => {
    const counterRef = db.doc('settings/counters');
    const snap = await tx.get(counterRef);
    let seq = (snap.get('orderSeq') || 0) + 1;
    const currentMonth = snap.get('month');
    if (currentMonth !== month) seq = 1; // sang tháng mới

    const orderCode = buildCode('LH', month, seq);
    tx.set(counterRef, { orderSeq: seq, month }, { merge: true });
    tx.set(db.doc(`orders/${orderCode}`), {
      ...data,
      phone: normalizePhone(data.phone),
      phoneLast4: phoneLast4(data.phone),
      status: 'moi',
      assignedTo: null,
      timeline: [
        { label: 'Mới', note: 'Khách đăng ký trực tuyến', at: now, by: 'Hệ thống' },
      ],
      createdAt: now,
      updatedAt: now,
    });
    return orderCode;
  });

  return { code };
});
```

Làm tương tự với `createTicket` (tiền tố `BH`). Gọi từ Flutter:

```dart
final result = await FirebaseFunctions.instance
    .httpsCallable('createOrder')
    .call({...});
final code = result.data['code'] as String;
```

---

## 5. Tra cứu không lộ dữ liệu khách hàng

Client **không được** đọc collection `orders` / `tickets`. Tra cứu đi qua callable
function, yêu cầu đúng mã **và** 4 số cuối:

```js
exports.lookupOrder = functions.https.onCall(async (request) => {
  const { code, last4 } = request.data || {};
  if (!code || !/^\d{4}$/.test(String(last4))) {
    throw new functions.https.HttpsError('invalid-argument', 'Thiếu mã hoặc 4 số cuối');
  }

  const ref = db.doc(`orders/${String(code).toUpperCase()}`);
  const snap = await ref.get();
  if (!snap.exists) return null;

  const order = snap.data();
  if (order.phoneLast4 !== String(last4)) return null;

  return {
    code: snap.id,
    packageName: order.packageName,
    price: order.price,
    customerName: order.customerName,
    // che bớt số điện thoại và địa chỉ nếu cần
    phone: maskPhone(order.phone),
    address: order.address,
    ward: order.ward,
    appointmentDate: order.appointmentDate.toMillis(),
    slot: order.slot,
    status: order.status,
    assignedTo: order.assignedTo,
    timeline: order.timeline,
    createdAt: order.createdAt.toMillis(),
  };
});
```

Thêm giới hạn tần suất (ví dụ 10 lần/phút/IP) bằng App Check + Redis hoặc
`firebase-functions-rate-limiter`.

---

## 6. Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isStaff() {
      return request.auth != null && request.auth.token.staff == true;
    }
    function isAdmin() {
      return isStaff() && request.auth.token.role == 'admin';
    }

    // Khách chỉ đọc gói đang hiển thị
    match /packages/{id} {
      allow read: if resource.data.active == true;
      allow read, write: if isStaff();
    }

    // Chỉ nhân viên đọc; ghi qua Cloud Function (Admin SDK bỏ qua rules)
    match /orders/{code} {
      allow read: if isStaff();
      allow update: if isStaff()
        && request.resource.data.diff(resource.data).affectedKeys()
             .hasOnly(['status', 'assignedTo', 'timeline', 'updatedAt']);
      allow create, delete: if false;
    }

    match /tickets/{code} {
      allow read: if isStaff();
      allow update: if isStaff()
        && request.resource.data.diff(resource.data).affectedKeys()
             .hasOnly(['status', 'assignedTo', 'timeline', 'updatedAt']);
      allow create, delete: if false;
    }

    match /staff/{uid} {
      allow read: if isStaff();
      allow write: if isAdmin();
    }

    match /settings/{doc} {
      allow read, write: if false; // chỉ Admin SDK
    }

    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

Custom claims được gán bằng script quản trị:

```js
await admin.auth().setCustomUserClaims(uid, { staff: true, role: 'admin' });
```

Tài khoản `admin` / `ktv01`… trong bản demo chỉ là dữ liệu mẫu; khi lên Firebase hãy
tạo user thật bằng `firebase auth:import` hoặc trang quản trị nội bộ.

---

## 7. Đồng bộ realtime

Thay `fetchOrders()` bằng listener:

```dart
FirebaseFirestore.instance
    .collection('orders')
    .orderBy('createdAt', descending: true)
    .snapshots()
    .listen((snapshot) {
  orders = snapshot.docs
      .map((doc) => Order.fromJson({...doc.data(), 'code': doc.id}))
      .toList();
  notifyListeners();
});
```

Vì `Order.fromJson` / `Ticket.fromJson` đã chấp nhận `Map<String, dynamic>`, chỉ cần
chuyển `Timestamp` sang `DateTime` (`toDate()` / milliseconds) trước khi parse — hoặc
bổ sung helper trong `models.dart`.

Gợi ý index (Firestore Console → Indexes):

| Collection | Trường |
| --- | --- |
| `orders` | `status` ↑, `createdAt` ↓ |
| `orders` | `assignedTo` ↑, `createdAt` ↓ |
| `tickets` | `status` ↑, `createdAt` ↓ |
| `tickets` | `assignedTo` ↑, `createdAt` ↓ |
| `packages` | `active` ↑, `sort` ↑ |

---

## 8. Các bước chuyển đổi đề xuất

1. `flutterfire configure` + `Firebase.initializeApp`.
2. Tạo collections & nhập dữ liệu mẫu từ `lib/data/seed.dart` bằng script Admin SDK.
3. Viết `FirestoreRepository` implement đúng interface ở mục 1.
4. Đổi `Store` để nhận repository; giữ nguyên toàn bộ page/widget.
5. Chuyển đăng nhập sang `FirebaseAuth.signInWithEmailAndPassword`, lưu `currentStaff`
   từ `staff/{uid}` + custom claims.
6. Triển khai `createOrder`, `createTicket`, `lookupOrder`, `lookupTicket` (callable).
7. Bật App Check, viết rules, kiểm thử bằng Firebase Emulator Suite.
8. Deploy Hosting + Functions.

Kiểm thử cục bộ:

```bash
firebase emulators:start --only auth,firestore,functions,hosting
```

---

## 9. Hosting

`firebase.json` cần rewrite SPA để `go_router` hoạt động với URL sạch:

```json
{
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [{ "source": "**", "destination": "/index.html" }]
  }
}
```

```bash
flutter build web --release
firebase deploy --only hosting
```

---

## 10. Lưu ý bảo mật

- Không bao giờ trả `phoneLast4` hoặc toàn bộ danh sách đơn về client khách.
- Không đặt API key bí mật trong mã Flutter; chỉ dùng cấu hình công khai của Firebase.
- Giới hạn kích thước/định dạng dữ liệu ở cả client và Cloud Function.
- Ghi log thao tác quản trị (ai đổi trạng thái, phân công ai) — hiện đã lưu trong `timeline`.
