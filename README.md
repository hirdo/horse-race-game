# Đua Ngựa Định Mệnh 🏇

Game đua ngựa vui nhộn chạy trên trình duyệt điện thoại. Nhập tên cả nhóm, thả ngựa ra đường đua, rồi để số phận chọn ra người được chọn (về nhất hoặc về bét) để làm một nhiệm vụ cho cả nhóm.

## Cách chơi

1. Mở `index.html` bằng trình duyệt (hoặc link GitHub Pages khi đã bật).
2. Nhập 2–20 tên người chơi (dán nhiều tên cách nhau bằng dấu phẩy cũng được).
3. Chọn người được chọn là **người về nhất** hay **người về bét**, ghi nhiệm vụ hoặc chọn nhanh một gợi ý.
4. Bấm **Vào chuồng xuất phát!** và hồi hộp theo dõi.

## Có gì trong cuộc đua

- Góc nhìn toàn cảnh: camera tự thu phóng để luôn thấy cả đoàn ngựa. Nút **Toàn cảnh** (hoặc chạm vào đường đua) để xem cả đường đua từ vạch xuất phát tới đích.
- Xoay ngang điện thoại để xem rộng hơn; nút toàn màn hình hiện ra khi trình duyệt cho phép.
- Sự kiện ngẫu nhiên: tăng tốc, cà rốt thần, ngủ gật, mải đuổi bướm, chạy ngược chiều.
- Chướng ngại vật rơi xuống đường đua (hàng rào, tảng đá, vũng bùn, vỏ chuối), hay nhắm vào ngựa dẫn đầu. Hàng rào và tảng đá có thể nhảy qua, còn không thì té chúi về trước. Trượt vỏ chuối thì lộn một vòng trên không. Ngựa chỉ té khi trúng vật cản, và vật cản còn hiện thêm một lúc để thấy rõ nguyên nhân.
- Ngựa chạy sát nhau có thể lấn làn húc nhau: cả hai cùng khựng lại, con bị húc khựng lâu hơn.
- Ngựa bị bỏ xa được tăng nhẹ tốc độ nên cuộc đua luôn sát nút tới cuối.
- Bình luận viên hài hước bằng tiếng Việt, quay chậm khi hai con ngựa kề vai nhau gần đích.
- Nhạc nền điệu galop tự sáng tác. Cả trận là một bài: vào 200m cuối, giai điệu cũ được chồng thêm bass chạy, trống con, nhân đôi quãng tám, nhanh dần và dâng tông tới vạch đích. Khi quay chậm chỉ còn tiếng tim đập. Kèm hiệu ứng âm thanh và kèn chiến thắng, tất cả tổng hợp bằng Web Audio, có nút tắt.
- Bục trao giải, bảng xếp hạng có thời gian và nút sao chép kết quả để gửi vào nhóm chat.
- **Xem lại (replay)** cuộc đua vừa xong ở màn kết quả: phát/dừng, kéo thanh tua (có vạch đánh dấu các diễn biến), tốc độ 0.5x/1x/2x, có cả bình luận và âm thanh. Bấm ▶ ở một dòng nhật ký để nhảy tới đúng khoảnh khắc đó. Phím tắt: Space phát/dừng, ←/→ tua 3 giây, Esc thoát.
- Nhật ký cuộc đua ở màn kết quả: ghi lại mọi diễn biến (đổi ngôi, tăng tốc, té, húc nhau, chướng ngại vật, thứ tự về đích) kèm giây và vị trí, lọc được theo từng người.
- Hơn 80 biệt danh chiến mã vui nhộn, mỗi trận ưu tiên tên chưa dùng ở trận trước.
- **Kết quả các lần trước**: 5 lần đua gần nhất (giờ đua, người được chọn, nhiệm vụ, bảng xếp hạng) được lưu trong trình duyệt, xem ở màn hình nhập tên và màn kết quả, sao chép lại được. Không cần tài khoản. Lịch sử gắn với từng máy và từng địa chỉ trang (link GitHub Pages và link mạng nội bộ là hai lịch sử riêng); chế độ ẩn danh sẽ không giữ lại. Xem lại (replay) chỉ có cho cuộc đua vừa xong.
- Logo con ngựa (`favicon.svg`, `favicon.ico`, `apple-touch-icon.png`) hiện trên tab trình duyệt và khi "Thêm vào màn hình chính" trên điện thoại.

## Chạy trên máy của bạn cho cả công ty dùng (mạng nội bộ)

Khi mạng công ty chặn link Vercel, bạn có thể cho máy mình làm "server" để đồng nghiệp cùng mạng (cùng Wi‑Fi/LAN) vào chơi.

1. Cài [Node.js](https://nodejs.org) (bản LTS) nếu máy chưa có.
2. Tải repo về (`git clone` hoặc Code → Download ZIP rồi giải nén).
3. Chạy server:
   - **Windows:** bấm đúp `start-lan.bat`.
   - **macOS/Linux:** mở Terminal trong thư mục này, chạy `node server.js`.
4. Cửa sổ sẽ in ra địa chỉ dạng `http://192.168.x.x:7101`. Gửi link đó cho mọi người.
5. Tắt server: nhấn `Ctrl+C` hoặc đóng cửa sổ.

Lưu ý:

- **Windows Firewall** sẽ hỏi lần đầu: chọn cho phép trên mạng **Private** (riêng). Nếu đã lỡ bấm chặn, vào *Windows Defender Firewall → Allow an app* và tích Node.js. Trên macOS bấm *Allow* khi được hỏi.
- Muốn đổi cổng: `node server.js 3000` (hoặc `start-lan.bat 3000`).
- Máy bạn phải bật và đang chạy server thì mọi người mới vào được. Địa chỉ IP có thể đổi khi bạn đổi mạng hoặc khởi động lại, khi đó gửi lại link mới.
- Nếu bạn có máy nhiều card mạng (VPN, Docker...), server in ra nhiều địa chỉ; chọn địa chỉ cùng dải với mạng công ty (thường `192.168.x.x` hoặc `10.x.x.x`).
- Font chữ tải từ Google Fonts; nếu công ty chặn thì game vẫn chạy, chỉ đổi sang font mặc định.
- Server chỉ trả về `index.html` và các file logo, không cho truy cập file nào khác trên máy bạn.

### Tự bật server mỗi khi mở máy (chạy ngầm)

Để khỏi phải mở cửa sổ mỗi ngày, cài server chạy ngầm, tự bật mỗi khi bạn đăng nhập máy. Không cần quyền Admin/sudo.

- **Windows:** bấm đúp `autostart\install-windows.bat`. Script tạo một shortcut trong thư mục Startup của bạn và bật server luôn (không hiện cửa sổ). Gỡ: bấm đúp `autostart\uninstall-windows.bat`.
- **Linux (systemd):** chạy `bash autostart/install-linux.sh` (cổng mặc định 7101; đổi cổng: `bash autostart/install-linux.sh 3000`). Script sẽ:
  - kiểm tra cổng còn trống, cài một systemd user service tự bật lại nếu server bị tắt;
  - bật *linger* để server chạy ngay khi máy khởi động, không cần đăng nhập;
  - nếu ufw hoặc firewalld đang bật, mở cổng cho các dải mạng nội bộ (10.x, 172.16–31.x, 192.168.x) — sẽ hỏi mật khẩu sudo. Bỏ qua bước này: `NO_FIREWALL=1 bash autostart/install-linux.sh`;
  - gọi thử server qua IP mạng nội bộ rồi in ra link để gửi mọi người.

  Xem trạng thái: `systemctl --user status dua-ngua-server`; xem log: `journalctl --user -u dua-ngua-server`. Gỡ (đóng luôn cổng tường lửa): `bash autostart/uninstall-linux.sh`. Đổi phiên bản Node (nvm) hoặc chuyển thư mục game thì chạy lại script cài.
- **macOS:** chạy `bash autostart/install-mac.sh` (dùng LaunchAgent, server bị tắt bất ngờ sẽ tự bật lại). Gỡ: `bash autostart/uninstall-mac.sh`. Nên để thư mục game ngoài Desktop/Documents/Downloads (ví dụ `~/horse-race-game`), vì macOS chặn chương trình chạy ngầm đọc các thư mục đó.

Trên Windows/macOS, link để gửi cho mọi người nằm trong `autostart/server.log`. Trên Linux, xem bằng `journalctl` như trên hoặc chạy `hostname -I` rồi thêm `:7101`. Lưu ý:

- Chạy `start-lan.bat` một lần trước để bấm cho phép Windows Firewall, vì khi chạy ngầm có thể bạn không thấy hộp thoại hỏi.
- Server bật sau khi bạn **đăng nhập**, không phải ngay lúc máy vừa khởi động. Khoá màn hình vẫn chạy, nhưng máy ngủ (sleep) thì mọi người không vào được.
- Đang chạy ngầm rồi thì đừng mở thêm `start-lan.bat`, sẽ báo cổng 7101 đã bị dùng.
- Nếu đổi chỗ thư mục game, gỡ rồi cài lại.

## Kỹ thuật

Toàn bộ game nằm trong một file `index.html` (HTML + CSS + JavaScript thuần, vẽ bằng Canvas), không cần build hay cài đặt gì. Tên người chơi chỉ lưu trong trình duyệt của bạn (localStorage) và được hiển thị bằng `textContent`, không chèn HTML.
