# Ghi chú phục vụ báo cáo thực tập

Tài liệu tóm tắt mục tiêu, phạm vi, thiết kế và kết quả kiểm thử của ứng dụng
**FPT Telecom Tuy Hòa – Cổng đăng ký & chăm sóc khách hàng**. Dùng để đối chiếu khi
viết báo cáo, thuyết trình hoặc bảo vệ.

---

## 1. Lý do chọn đề tài

Website đại lý FPT Telecom Tuy Hòa hiện có đầy đủ phần **giới thiệu – bảng giá – khuyến mãi**
nhưng thiếu phần nghiệp vụ phía sau:

- Nút "Đăng ký ngay" chỉ là liên kết `#`, không có biểu mẫu, không lưu dữ liệu.
- Không có mã đơn, không có nơi tra cứu tiến độ.
- Không có kênh báo hỏng trực tuyến.
- Không có công cụ để nhân viên quản lý đơn, phân công kỹ thuật viên.

Vì vậy đề tài tập trung xây dựng **phần còn thiếu**: luồng đăng ký → sinh mã → tra cứu,
luồng báo hỏng → xử lý, và bảng điều khiển nội bộ. Không xây lại phần giới thiệu/bảng giá
mà website đã có.

---

## 2. Mục tiêu

| Mục tiêu | Cách thể hiện trong sản phẩm |
| --- | --- |
| Số hoá quy trình đăng ký lắp đặt | Biểu mẫu 3 bước, chọn gói/ngày/khung giờ, sinh mã `LH-…` |
| Minh bạch tiến độ cho khách | Tra cứu bằng mã + 4 số cuối, hiển thị trạng thái và lịch sử |
| Tiếp nhận sự cố trực tuyến | Gửi phiếu báo hỏng, sinh mã `BH-…`, phân loại sự cố |
| Hỗ trợ nhân viên vận hành | Admin cập nhật trạng thái, phân công KTV, quản lý bảng giá |
| Chạy được, dễ demo | Flutter Web, dữ liệu mẫu, tài khoản demo, khôi phục dữ liệu |
| Có lộ trình mở rộng | Kiến trúc `Storage` + tài liệu chuyển Firebase |

---

## 3. Phạm vi

**Trong phạm vi**

- Module 2: Đăng ký lắp đặt.
- Module 3: Báo hỏng và tra cứu trạng thái.
- Module 4: Quản trị, phân công kỹ thuật viên.
- Trang liên hệ/landing tối giản để dẫn vào các module.

**Ngoài phạm vi (định hướng phát triển)**

- Thanh toán trực tuyến, hoá đơn điện tử.
- Quản lý hợp đồng, kho thiết bị, chấm công KTV.
- Ứng dụng di động native.
- Đồng bộ dữ liệu thật với hệ thống FPT.

---

## 4. Yêu cầu chức năng và nơi triển khai

### 4.1. Khách hàng

| Mã | Yêu cầu | Triển khai |
| --- | --- | --- |
| KH-01 | Xem danh sách gói theo loại | `pages/packages_page.dart`, `widgets/package_grid.dart` |
| KH-02 | So sánh gói cước | Hộp thoại so sánh trong `packages_page.dart` |
| KH-03 | Đăng ký lắp đặt | `pages/register_page.dart` → `Store.createOrder` |
| KH-04 | Nhận mã đơn | `pages/register_success_page.dart`, `buildCode` |
| KH-05 | Tra cứu đơn | `pages/lookup_page.dart` → `Store.lookupOrder` |
| KH-06 | Gửi báo hỏng | `pages/support_page.dart` → `Store.createTicket` |
| KH-07 | Tra cứu phiếu | `lookup_page.dart` → `Store.lookupTicket` |
| KH-08 | Xem thông tin liên hệ | `pages/contact_page.dart` |
| KH-09 | Ghim vị trí lắp đặt / sự cố | `widgets/location_field.dart` → `Store.createOrder` / `Store.createTicket` |

### 4.2. Quản trị

| Mã | Yêu cầu | Triển khai |
| --- | --- | --- |
| QT-01 | Đăng nhập nội bộ | `pages/admin/login_page.dart`, guard trong `router.dart` |
| QT-02 | Thống kê tổng quan | `pages/admin/dashboard_page.dart` |
| QT-03 | Danh sách & lọc đơn | `pages/admin/orders_page.dart` |
| QT-04 | Cập nhật trạng thái đơn | `pages/admin/order_detail_page.dart` |
| QT-05 | Phân công KTV cho đơn | `Store.assignOrder` + dropdown trong order detail |
| QT-06 | Xử lý phiếu báo hỏng | `pages/admin/tickets_page.dart` |
| QT-07 | Phân công KTV cho phiếu | `Store.assignTicket` |
| QT-08 | Quản lý gói cước | `pages/admin/packages_page.dart`, `Store.upsertPackage` |
| QT-09 | Khôi phục dữ liệu demo | `Store.resetDemoData` |
| QT-10 | Xem vị trí, mở bản đồ & dẫn đường | `LocationSummary` trong `order_detail_page.dart`, `tickets_page.dart` |

---

## 5. Thiết kế dữ liệu (bản cục bộ)

```
PackageItem ──┐
              ├── Order (mã LH, snapshot tên/giá gói, lịch hẹn, trạng thái, KTV, timeline)
Staff ────────┤
              └── Ticket (mã BH, sự cố, trạng thái, KTV, timeline)
TimelineEvent (label, note, at, by)
```

Điểm thiết kế đáng chú ý:

- **Snapshot giá**: `Order` lưu `packageName` và `price` tại thời điểm đặt, nên đổi bảng
  giá sau này không làm sai đơn cũ.
- **Vị trí**: `Order` và `Ticket` có thêm `latitude`/`longitude` (nullable). Tọa độ là nguồn
  dữ liệu chính để kỹ thuật viên điều hướng; phần địa chỉ chữ vẫn giữ nguyên và sửa được.
  Đơn/phiếu cũ không có tọa độ vẫn hoạt động bình thường (`hasLocation == false`).
- **Timeline**: mọi thay đổi trạng thái/phân công đều thêm một `TimelineEvent`, vừa để
  khách theo dõi vừa là nhật ký kiểm toán đơn giản.
- **Tra cứu bảo mật**: yêu cầu mã **và** 4 số cuối điện thoại; không có API trả toàn bộ
  danh sách đơn ra ngoài.
- **Storage trừu tượng**: Hive (IndexedDB) khi chạy trình duyệt, tự fallback bộ nhớ tạm
  nếu môi trường không hỗ trợ.

---

## 6. Luồng nghiệp vụ chính

### 6.1. Đăng ký lắp đặt

```
Khách chọn gói
   → nhập họ tên, SĐT, địa chỉ, phường/xã
   → (tuỳ chọn) ghim vị trí trên bản đồ hoặc dùng GPS trình duyệt
   → chọn ngày hẹn (≤ 30 ngày) + khung giờ
   → xem lại, đồng ý xử lý dữ liệu
   → Store.createOrder: cấp số, sinh mã LH-YYMM-####
   → lưu đơn + timeline "Mới"
   → hiển thị mã đơn, nút tra cứu
```

### 6.2. Xử lý đơn (quản trị)

```
Đơn mới → Đã liên hệ → Đã hẹn lắp → Đang lắp đặt → Hoàn thành
                                              ↘ Đã huỷ
```

Mỗi bước có thể kèm ghi chú và được ghi vào lịch sử. Admin có thể phân công KTV ở bất kỳ
bước nào trước khi hoàn thành.

### 6.3. Báo hỏng

```
Khách gửi mô tả sự cố
   → (tuỳ chọn) ghim vị trí modem/tivi trên bản đồ
   → Store.createTicket sinh mã BH-YYMM-####
   → Quản trị phân công KTV, chuyển "Đang xử lý"
   → KTV mở bản đồ/dẫn đường từ tọa độ, xử lý xong chuyển "Đã xong" kèm ghi chú
   → Khách tra cứu thấy trạng thái + lịch sử
```

---

## 7. Kiểm thử

Chạy `flutter test`: **26/26 bài đạt** (23 bài đơn vị + 3 bài smoke test giao diện).

| Nhóm | Nội dung |
| --- | --- |
| Định dạng | `formatVnd`, `formatDate`, `formatDateTime`, `buildCode`, `sequenceFromCodes`, `formatCoords`, link Google Maps |
| Dữ liệu nhập | Chuẩn hoá SĐT, validator họ tên/SĐT/địa chỉ/mô tả/mã tra cứu/4 số cuối |
| Store | Tạo đơn, tra cứu đúng-sai, chống trùng mã, đổi trạng thái có lịch sử, phân công, tạo/tra cứu phiếu, đăng nhập, quản lý gói, reset dữ liệu, lưu tọa độ qua JSON |

Kiểm tra tĩnh: `flutter analyze` → **No issues found**.

Build: `flutter build web --release` → **√ Built build\web**.

---

## 8. Hạn chế và hướng phát triển

| Hạn chế hiện tại | Hướng khắc phục |
| --- | --- |
| Dữ liệu lưu cục bộ trên từng trình duyệt | Chuyển Firestore (xem `docs/FIREBASE.md`) |
| Đăng nhập demo, mật khẩu nằm trong seed | Firebase Auth + custom claims, mật khẩu do Auth quản lý |
| Chưa gửi email/SMS xác nhận | Cloud Functions + SendGrid/Twilio |
| Chưa có thông báo đẩy | FCM hoặc Zalo ZNS |
| Chưa có phân quyền chi tiết theo khu vực | Thêm `area` + rules/query theo `assignedTo` |
| Bảng giá là dữ liệu tham khảo | Đồng bộ từ hệ thống giá chính thức |
| GPS trình duyệt chỉ chạy trên HTTPS/localhost, sai số 20–100 m khi trong nhà/hẻm | Cho phép ghim tay trên bản đồ (đã có); nếu triển khai thật, dùng Place Autocomplete hoặc cho KTV xác nhận lại |
| Nominatim giới hạn ~1 yêu cầu/giây và địa chỉ tiếng Việt có thể chưa đầy đủ | Cache kết quả, hoặc chuyển sang Goong/Map4D/Google Geocoding khi có kinh phí |

---

## 9. Kịch bản demo gợi ý (5–7 phút)

1. Trang chủ → giới thiệu nhanh 3 module.
2. Gói cước → lọc/so sánh → chọn **Internet Giga** → Đăng ký.
3. Điền biểu mẫu, ghim vị trí trên bản đồ (hoặc bấm **Vị trí hiện tại**), chọn lịch hẹn
   → nhận mã `LH-…`; sao chép mã.
4. Tra cứu bằng mã + 4 số cuối → thấy trạng thái "Mới".
5. Đăng nhập `admin / 123456` → Tổng quan → mở đơn vừa tạo → chỉ ra tọa độ và bấm
   **Dẫn đường** để mở Google Maps.
6. Phân công `ktv01`, chuyển "Đã liên hệ" → "Đã hẹn lắp" kèm ghi chú.
7. Quay lại trang tra cứu của khách → thấy trạng thái và lịch sử vừa cập nhật.
8. Gửi một phiếu báo hỏng (có ghim vị trí) → xử lý trong admin → mở hộp thoại phiếu để
   xem vị trí → tra cứu phiếu.
9. Kết thúc: nêu kiến trúc, kiểm thử, lộ trình Firebase.

---

## 10. Câu hỏi thường gặp khi bảo vệ

**Vì sao dùng Flutter Web thay vì web truyền thống?**
Một mã nguồn có thể chạy web và mobile, phù hợp mục tiêu học Flutter; giao diện đồng nhất,
dễ demo, có sẵn hệ sinh thái widget.

**Vì sao lưu cục bộ?**
Đủ cho phạm vi báo cáo/thực tập, chạy offline, không cần cấu hình server. Kiến trúc đã tách
`Storage`/`Store` để chuyển Firebase mà không sửa UI.

**Làm sao bảo vệ dữ liệu khách?**
Tra cứu cần mã + 4 số cuối; khi lên Firebase, rules chặn đọc công khai và tra cứu đi qua
Cloud Function trả dữ liệu đã lược bớt.

**Vì sao lưu tên/giá gói trong đơn?**
Để đơn cũ không bị thay đổi khi bảng giá cập nhật — yêu cầu quan trọng của hệ thống đơn hàng.

**Vì sao chọn bản đồ miễn phí thay vì Google Maps?**
`flutter_map` + OpenStreetMap + Nominatim không cần API key và thẻ tín dụng, phù hợp đồ án
sinh viên; vẫn đủ ghim vị trí và gợi ý địa chỉ. Khi triển khai thật có thể đổi sang nhà cung
cấp có SLA mà không đổi kiến trúc, vì chỉ lớp `location_field.dart` phụ thuộc bản đồ.

**Vị trí của khách có bị lộ không?**
Tọa độ chỉ lưu trong đơn/phiếu và chỉ hiển thị trong khu vực quản trị đã đăng nhập; khách
được thông báo và có thể không ghim, chỉ nhập địa chỉ bằng chữ.

**Điểm khác biệt so với website hiện tại?**
Website hiện tại chỉ giới thiệu và dẫn khách gọi điện; ứng dụng bổ sung biểu mẫu có lưu dữ
liệu, mã đơn, tra cứu, báo hỏng, ghim vị trí và công cụ vận hành nội bộ.
