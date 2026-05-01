#include <stdio.h>
#include "patchelf_lib.h"

int main(int argc, char *argv[]) {
  (void)argc;
  (void)argv;
  printf("patchelf_lib_tag=0x%X\n", patchelf_lib_tag());
  return 0;
}
