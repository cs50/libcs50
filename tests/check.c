#include <stdio.h>
#include "cs50.h"

// make check gives this the lines in check.in and compares what it prints with check.out.
// All functions but get_string get invalid lines first, so they have to prompt again.
// The number for get_long needs a long of 64 bits.
int main(void)
{
    char c = get_char("%i. Enter a %s: ", 1, "char");
    printf("%c\n", c);

    double d = get_double("%i. Enter a %s: ", 2, "double");
    printf("%g\n", d);

    float f = get_float("%i. Enter a %s: ", 3, "float");
    printf("%g\n", (double) f);

    int i = get_int("%i. Enter a %s: ", 4, "int");
    printf("%i\n", i);

    long l = get_long("%i. Enter a %s: ", 5, "long");
    printf("%li\n", l);

    long long ll = get_long_long("%i. Enter a %s: ", 6, "long long");
    printf("%lli\n", ll);

    string s = get_string("%i. Enter a %s: ", 7, "string");
    printf("%s\n", s == NULL ? "NULL" : s);
}
