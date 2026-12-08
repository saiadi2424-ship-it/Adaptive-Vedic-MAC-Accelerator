#include "xil_io.h"
#include "xil_printf.h"

#define MAC_BASE        0x40000000U

#define REG_CONTROL     0x00U
#define REG_STATUS      0x04U
#define REG_A_INPUT     0x08U
#define REG_B_INPUT     0x0CU
#define REG_ACC_INPUT   0x10U
#define REG_PRODUCT     0x14U
#define REG_MAC_RESULT  0x18U

#define START_BIT       0x01U
#define DONE_BIT        0x02U


/* Read decimal number from UART */
static unsigned int read_number(void)
{
    char c;
    unsigned int value = 0;

    while (1)
    {
        c = inbyte();

        if (c == '\r' || c == '\n')
        {
            xil_printf("\r\n");
            return value;
        }

        if (c >= '0' && c <= '9')
        {
            value = value * 10 + (c - '0');
            outbyte(c);
        }
    }
}


/* Execute one MAC operation */
static unsigned int mac_run(unsigned int A,
                            unsigned int B,
                            unsigned int ACC)
{
    unsigned int status;
    unsigned int product;
    unsigned int result;

    /* Write inputs */
    Xil_Out32(MAC_BASE + REG_A_INPUT, A);
    Xil_Out32(MAC_BASE + REG_B_INPUT, B);
    Xil_Out32(MAC_BASE + REG_ACC_INPUT, ACC);

    /* Start accelerator */
    Xil_Out32(MAC_BASE + REG_CONTROL, START_BIT);

    /* Wait for completion */
    do
    {
        status = Xil_In32(MAC_BASE + REG_STATUS);
    }
    while ((status & DONE_BIT) == 0U);

    /* Read results */
    product = Xil_In32(MAC_BASE + REG_PRODUCT);
    result  = Xil_In32(MAC_BASE + REG_MAC_RESULT);

    xil_printf("\r\n========== RESULT ==========\r\n");
    xil_printf("A          = %u\r\n", A);
    xil_printf("B          = %u\r\n", B);
    xil_printf("ACC in     = %u\r\n", ACC);
    xil_printf("Product    = %u\r\n", product);
    xil_printf("MAC Result = %u\r\n", result);

    /* Display mode from input condition */
    if ((A == 0U) || (B == 0U))
    {
        xil_printf("Mode       = ZERO\r\n");
    }
    else if ((A == 1U) || (B == 1U))
    {
        xil_printf("Mode       = ONE\r\n");
    }
    else
    {
        xil_printf("Mode       = NORMAL\r\n");
    }

    xil_printf("============================\r\n");

    return result;
}


int main(void)
{
    unsigned int A;
    unsigned int B;
    unsigned int ACC;
    char choice;

    xil_printf("\r\n\r\n");
    xil_printf("========================================\r\n");
    xil_printf("       VEDIC MAC ACCELERATOR\r\n");
    xil_printf("========================================\r\n");

    /* Initial accumulator entered only once */
    xil_printf("\r\nEnter Initial ACC (0-65535): ");
    ACC = read_number();

    if (ACC > 65535U)
    {
        xil_printf("Invalid ACC!\r\n");
        return 0;
    }

    while (1)
    {
        xil_printf("\r\nCurrent ACC = %u\r\n", ACC);

        xil_printf("Enter A (0-255): ");
        A = read_number();

        if (A > 255U)
        {
            xil_printf("Invalid A! Enter 0-255.\r\n");
            continue;
        }

        xil_printf("Enter B (0-255): ");
        B = read_number();

        if (B > 255U)
        {
            xil_printf("Invalid B! Enter 0-255.\r\n");
            continue;
        }

        xil_printf("\r\nExecuting...\r\n");

        /*
         * MAC result becomes the accumulator
         * for the next operation.
         */
        ACC = mac_run(A, B, ACC);

        xil_printf("\r\nRun another? (Y/N): ");
        choice = inbyte();
        outbyte(choice);
        xil_printf("\r\n");

        if (choice == 'N' || choice == 'n')
            break;
    }

    xil_printf("\r\n========================================\r\n");
    xil_printf("              TEST DONE\r\n");
    xil_printf("========================================\r\n");

    return 0;
}