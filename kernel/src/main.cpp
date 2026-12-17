#include <stdint.h>

static volatile uint16_t* const VGA =
    reinterpret_cast<volatile uint16_t*>(0xB8000);

static constexpr uint8_t WHITE_ON_BLACK = 0x0F;

extern "C" int asm_sub(int from, int by);

static void clear_screen()
{
    for (int i = 0; i < 80 * 25; ++i)
    {
        VGA[i] = (WHITE_ON_BLACK << 8) | ' ';
    }
}

static void print(const char* text)
{
    static int position = 0;

    while (*text)
    {
        if (*text == '\n') { position = (position / 80 + 1) * 80; ++text; continue; }
        VGA[position++] =
            (WHITE_ON_BLACK << 8) | static_cast<uint8_t>(*text++);
    }
}

extern "C" [[noreturn]] void kernel_main()
{
    clear_screen();

    print("North Star x86-64 Kernel");
    print("\n");

    print("Successfully loaded and executed C++!");
    print("\n");

    int sub = asm_sub(20, 7);
    if (sub == 13){
        print("Functions are working.");
        print("\n");
    }

    for (;;)
    {
        asm volatile ("hlt");
    }
}
