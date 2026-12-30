#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xuartlite_l.h"

/* RGB LED IP */
#define RGBLED_BASEADDR XPAR_RGBLED_IP_0_S00_AXI_BASEADDR

/* UART */
#define UART_BASEADDR XPAR_AXI_UARTLITE_0_BASEADDR

/* Register offsets */
#define LED0_R  0x00
#define LED0_G  0x04
#define LED0_B  0x08

#define LED1_R  0x0C
#define LED1_G  0x10
#define LED1_B  0x14

#define INPUT_SIZE  96

/* UART transmit */
static void uart_putc(char c)
{
    XUartLite_SendByte(UART_BASEADDR, (u8)c);
}

/* UART receive */
static char uart_getc(void)
{
    return (char)XUartLite_RecvByte(UART_BASEADDR);
}

/* Read one line from UART */
static int uart_read_line(char *buffer, int max_len)
{
    static int skip_lf = 0;
    int index = 0;
    int overflow = 0;
    char c;

    while (1)
    {
        c = uart_getc();

        if (skip_lf)
        {
            skip_lf = 0;
            if (c == '\n')
                continue;
        }

        if (c == '\r' || c == '\n')
        {
            if (c == '\r')
                skip_lf = 1;

            uart_putc('\r');
            uart_putc('\n');

            buffer[index] = '\0';

            return overflow ? -1 : index;
        }

        /* Backspace */
        if (c == '\b' || c == 127)
        {
            if (index > 0 && !overflow)
            {
                index--;
                uart_putc('\b');
                uart_putc(' ');
                uart_putc('\b');
            }
            continue;
        }

        /* Accept printable characters */
        if (c >= 32 && c <= 126)
        {
            if (index < max_len - 1 && !overflow)
            {
                buffer[index++] = c;
                uart_putc(c);
            }
            else
            {
                overflow = 1;
            }
        }
    }
}

/* Parse exactly six decimal values (0..255) */
static int parse_rgb_values(char *input, u32 values[6])
{
    char *p = input;
    u32 value;
    int i;

    for (i = 0; i < 6; i++)
    {
        while (*p == ' ' || *p == '\t')
            p++;

        if (*p < '0' || *p > '9')
            return 0;

        value = 0;

        while (*p >= '0' && *p <= '9')
        {
            value = value * 10 + (*p - '0');

            if (value > 255)
                return 0;

            p++;
        }

        if (*p != '\0' && *p != ' ' && *p != '\t')
            return 0;

        values[i] = value;
    }

    while (*p == ' ' || *p == '\t')
        p++;

    return (*p == '\0');
}

/* Write six RGB registers */
static void rgbled_set(u32 values[6])
{
    Xil_Out32(RGBLED_BASEADDR + LED0_R, values[0]);
    Xil_Out32(RGBLED_BASEADDR + LED0_G, values[1]);
    Xil_Out32(RGBLED_BASEADDR + LED0_B, values[2]);

    Xil_Out32(RGBLED_BASEADDR + LED1_R, values[3]);
    Xil_Out32(RGBLED_BASEADDR + LED1_G, values[4]);
    Xil_Out32(RGBLED_BASEADDR + LED1_B, values[5]);
}

/* Display current RGB values */
static void rgbled_show(void)
{
    xil_printf("\r\nCurrent RGB values:\r\n");

    xil_printf("LED0: R=%d G=%d B=%d\r\n",
        (int)Xil_In32(RGBLED_BASEADDR + LED0_R),
        (int)Xil_In32(RGBLED_BASEADDR + LED0_G),
        (int)Xil_In32(RGBLED_BASEADDR + LED0_B));

    xil_printf("LED1: R=%d G=%d B=%d\r\n",
        (int)Xil_In32(RGBLED_BASEADDR + LED1_R),
        (int)Xil_In32(RGBLED_BASEADDR + LED1_G),
        (int)Xil_In32(RGBLED_BASEADDR + LED1_B));
}

/* Main program */
int main(void)
{
    char input[INPUT_SIZE];
    int length;

    u32 values[6] = {0, 0, 0, 0, 0, 0};

    /* Initialize all LED channels */
    rgbled_set(values);

    xil_printf("\r\n");
    xil_printf("================================\r\n");
    xil_printf("   RGB LED PWM CONTROLLER\r\n");
    xil_printf("   Arty A7-35T / MicroBlaze\r\n");
    xil_printf("================================\r\n");

    xil_printf("PWM channels: 6\r\n");
    xil_printf("Resolution: 8-bit\r\n");
    xil_printf("Range: 0 - 255\r\n");

    while (1)
    {
        xil_printf("\r\nEnter R0 G0 B0 R1 G1 B1:\r\n");
        xil_printf("> ");

        length = uart_read_line(input, INPUT_SIZE);

        if (length <= 0)
        {
            xil_printf("ERROR: Invalid or empty input!\r\n");
            continue;
        }

        if (!parse_rgb_values(input, values))
        {
            xil_printf("ERROR: Enter exactly 6 values (0-255).\r\n");
            continue;
        }

        /* Update both RGB LEDs */
        rgbled_set(values);

        xil_printf("\r\nRGB values updated successfully!\r\n");

        rgbled_show();
    }

    return 0;
}
