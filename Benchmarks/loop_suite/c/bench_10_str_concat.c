#include <stdio.h>
#include <string.h>
#include <time.h>
#include <stdlib.h>

int main() {
    char* s = (char*)malloc(1);
    s[0] = '\0';
    size_t len = 0;
    
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    
    for (int i = 0; i < 100000; i++) {
        s = (char*)realloc(s, len + 2);
        s[len++] = 'a';
        s[len] = '\0';
    }
                
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[10] Str Concat 100k: %.2f ms (len=%zu)\n", ms, len);
    free(s);
    return 0;
}