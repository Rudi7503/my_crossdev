#include <stdio.h>
#include <stdint.h>

extern uint32_t test_mac_probe(uint32_t *second_read);

int main(void)
{
    uint32_t second = 0xDEADBEEF;
    uint32_t first = test_mac_probe(&second);
    printf("MAC probe: first=0x%08lx second=0x%08lx\n",
           (unsigned long)first, (unsigned long)second);
    return 0;
}
