# RGBLED_PWM
## Báo cáo môn học: Thiết kế hệ thống nhúng

**Đề tài:** Thiết kế IP điều khiển hai LED RGB bằng PWM 8-bit trên FPGA Arty A7-35T.

**Sinh viên thực hiện:** Phạm Quang Thông  
**Mã sinh viên:** DT070143  
**Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc  
**Đơn vị:** Học viện Kỹ thuật Mật mã

---

## 1. Giới thiệu đề tài

Đề tài xây dựng một hệ thống nhúng sử dụng FPGA Digilent Arty A7-35T, cho phép điều khiển hai LED RGB thông qua phương pháp điều chế độ rộng xung (PWM).

Hệ thống sử dụng IP tùy chỉnh `rgbled_ip`, cung cấp sáu kênh điều khiển tương ứng với ba thành phần màu Red, Green và Blue của hai LED RGB.

Các giá trị điều khiển được nhập từ máy tính thông qua giao tiếp UART. Bộ xử lý MicroBlaze tiếp nhận dữ liệu, sau đó cập nhật các thanh ghi của IP thông qua bus AXI4-Lite.

## 2. Mục tiêu

- Tìm hiểu nguyên lý hoạt động của PWM và ứng dụng trong điều khiển LED RGB.
- Thiết kế lõi PWM sáu kênh bằng ngôn ngữ VHDL.
- Xây dựng và đóng gói IP tùy chỉnh `rgbled_ip` với giao tiếp AXI4-Lite.
- Tích hợp IP vào hệ thống nhúng sử dụng MicroBlaze.
- Phát triển chương trình C trên Vitis để điều khiển LED thông qua UART.
- Mô phỏng, kiểm tra và đánh giá hoạt động trên kit FPGA thực tế.

## 3. Công nghệ và thiết bị

| Thành phần | Công nghệ / Thiết bị |
|---|---|
| Kit FPGA | Digilent Arty A7-35T |
| FPGA | Xilinx Artix-7 XC7A35T |
| Thiết kế phần cứng | Vivado 2022.2 |
| Phát triển phần mềm | Vitis 2022.2 |
| Ngôn ngữ mô tả phần cứng | VHDL |
| Ngôn ngữ lập trình | C |
| Bộ xử lý | MicroBlaze |
| Giao tiếp nội bộ | AXI4-Lite |
| Giao tiếp máy tính | UART |
| IP tùy chỉnh | rgbled_ip |

## 4. Kiến trúc hệ thống

Hệ thống gồm các thành phần chính:

- **MicroBlaze:** thực thi chương trình điều khiển được viết bằng C.
- **AXI Interconnect:** kết nối bộ xử lý với các ngoại vi AXI.
- **AXI UART Lite:** nhận và truyền dữ liệu giữa FPGA và máy tính.
- **rgbled_ip:** chứa sáu thanh ghi điều khiển và lõi PWM.
- **rgbled_pwm_core:** tạo sáu tín hiệu PWM độc lập để điều khiển hai LED RGB.

Luồng điều khiển:

1. Người dùng nhập sáu giá trị RGB từ máy tính.
2. MicroBlaze nhận dữ liệu thông qua UART.
3. Chương trình kiểm tra tính hợp lệ của dữ liệu.
4. Sáu giá trị được ghi vào các thanh ghi của IP qua AXI4-Lite.
5. Lõi PWM tạo tín hiệu điều khiển các thành phần màu.
6. Chương trình đọc lại thanh ghi và hiển thị kết quả trên UART.

## 5. Bản đồ thanh ghi

IP `rgbled_ip` sử dụng sáu thanh ghi điều khiển, mỗi thanh ghi có độ rộng 32-bit. Tám bit thấp nhất được sử dụng làm giá trị điều khiển PWM.

| Offset | Thanh ghi | Chức năng |
|---|---|---|
| `0x00` | slv_reg0 | LED0 - Red |
| `0x04` | slv_reg1 | LED0 - Green |
| `0x08` | slv_reg2 | LED0 - Blue |
| `0x0C` | slv_reg3 | LED1 - Red |
| `0x10` | slv_reg4 | LED1 - Green |
| `0x14` | slv_reg5 | LED1 - Blue |

Địa chỉ cơ sở trong cấu hình hệ thống:

- AXI UART Lite: `0x40600000`
- RGBLED IP: `0x44A00000`

## 6. Điều khiển thông qua UART

Chương trình nhận sáu giá trị thập phân theo định dạng:

```text
R0 G0 B0 R1 G1 B1
```

Mỗi giá trị nằm trong khoảng từ 0 đến 255.

**Ví dụ:**

```text
255 0 0 0 255 0
```

Kết quả mong đợi:

- LED0 hiển thị màu đỏ.
- LED1 hiển thị màu xanh lá.

Một số trường hợp kiểm tra khác:

| Dữ liệu | Kết quả |
|---|---|
| `0 0 255 255 255 0` | LED0 xanh dương, LED1 vàng |
| `128 128 128 128 128 128` | Cả hai LED nhận cùng mức điều khiển |
| `255 255 255 255 255 255` | Cả hai LED nhận giá trị điều khiển lớn nhất |
| `0 0 0 0 0 0` | Cả hai LED tắt |

**Lưu ý kỹ thuật:** Phiên bản lõi PWM hiện tại sử dụng bộ đếm 9-bit, chạy từ 0 đến 511. Giá trị điều khiển đầu vào là 8-bit. Vì vậy, giá trị 255 tương ứng khoảng 49,8% thời gian mức cao trong chu kỳ 512 xung clock, theo đúng cấu hình đã triển khai.

## 7. Cấu trúc repository

```text
RGBLED_PWM/
│
├── README.md
│
├── report/
│   └── RGBLED_PWM_Bao_Cao_Da_Can_Chinh.pdf
│
├── src/
│   ├── main.c
│   ├── rgbled_pwm_core.vhd
│   ├── rgbled_ip_v1_0.vhd
│   ├── rgbled_ip_v1_0_S00_AXI.vhd
│   └── tb_rgbled_pwm_core.vhd
│
├── constraints/
│   └── rgbled.xdc
│
└── hardware/
    ├── block_design/
    │   └── design_1.bd
    │
    ├── wrapper/
    │   └── design_1_wrapper.v
    │
    └── ip_repo/
        └── rgbled_ip/
            ├── component.xml
            └── hdl/
```

*Lưu ý: Thư mục `hardware/` chứa các file thiết kế Vivado được bổ sung khi đưa Block Design và IP Repository lên GitHub. Nếu chưa tải các file này, hãy thêm sau khi hoàn tất việc xuất project phần cứng.*

## 8. Kết quả kiểm thử

Hệ thống đã được kiểm tra qua hai giai đoạn:

**Mô phỏng trên Vivado**
- Kiểm tra hoạt động của bộ đếm PWM.
- Kiểm tra sáu kênh đầu ra độc lập.
- Kiểm tra các giá trị điều khiển 0, 64, 128, 192 và 255.
- Kiểm tra reset và số chu kỳ mức cao của từng đầu ra.

**Thử nghiệm trên phần cứng**
- Kiểm tra các màu cơ bản và màu phối trộn.
- Kiểm tra khả năng điều khiển đồng thời hai LED.
- Kiểm tra riêng từng kênh R, G, B.
- Đọc lại giá trị thanh ghi qua UART để đối chiếu.

Thiết kế đã hoàn tất quá trình Implementation và Generate Bitstream trên Vivado. Kết quả kiểm tra DRC không ghi nhận vi phạm trong lần triển khai được báo cáo.

## 9. Báo cáo và tài liệu

Báo cáo chi tiết của đề tài được lưu tại:

[`report/RGBLED_PWM_Bao_Cao_Da_Can_Chinh.pdf`](report/RGBLED_PWM_Bao_Cao_Da_Can_Chinh.pdf)

Repository chứa mã nguồn VHDL, chương trình C, Testbench, file XDC và các tài liệu phần cứng liên quan đến thiết kế.

## 10. Tác giả

**Phạm Quang Thông**  
Sinh viên – Học viện Kỹ thuật Mật mã  
Môn học: Thiết kế hệ thống nhúng

GitHub: [zuri1476](https://github.com/zuri1476)
