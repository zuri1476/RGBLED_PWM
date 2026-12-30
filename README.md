# RGBLED_PWM
## Thiết kế hệ thống nhúng

### 1. Giới thiệu
Đề tài thiết kế IP điều khiển hai LED RGB bằng PWM 8-bit
trên FPGA Digilent Arty A7-35T.

Hệ thống sử dụng MicroBlaze, giao tiếp AXI4-Lite
và UART để nhận dữ liệu điều khiển từ máy tính.

### 2. Công nghệ sử dụng
- FPGA: Digilent Arty A7-35T
- FPGA Family: Xilinx Artix-7
- Vivado 2022.2
- Vitis 2022.2
- VHDL
- C
- AXI4-Lite
- UART

### 3. Chức năng
- Điều khiển hai LED RGB.
- Sáu kênh PWM độc lập.
- Giá trị điều khiển 8-bit, từ 0 đến 255.
- Nhập dữ liệu qua UART.
- Đọc lại các thanh ghi để kiểm tra.

### 4. Cấu trúc mã nguồn
- src/: Mã nguồn VHDL, C và Testbench.
- constraints/: File ràng buộc chân FPGA.
- RGBLED_PWM_Bao_Cao_TKHTN.pdf: Báo cáo môn học hoàn chỉnh.

### 5. Định dạng dữ liệu UART
R0 G0 B0 R1 G1 B1

Ví dụ:
255 0 0 0 255 0

LED0: Đỏ
LED1: Xanh lá

### 6. Bản đồ thanh ghi
| Offset | Chức năng |
|---|---|
| 0x00 | LED0 Red |
| 0x04 | LED0 Green |
| 0x08 | LED0 Blue |
| 0x0C | LED1 Red |
| 0x10 | LED1 Green |
| 0x14 | LED1 Blue |

### 7. Báo cáo
Xem file:
report/RGBLED_PWM_Bao_Cao_Da_Can_Chinh.pdf
