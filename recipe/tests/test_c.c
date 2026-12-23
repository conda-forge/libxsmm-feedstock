/* Generate a small DGEMM kernel and compare it with a reference result. */
#include <libxsmm.h>
#include <math.h>
#include <stdio.h>

enum { M = 13, N = 5, K = 7 };

int main(void) {
  double a[M * K], b[K * N], c[M * N], ref[M * N];
  int i, j, l;
  const libxsmm_gemm_shape shape = libxsmm_create_gemm_shape(M, N, K, M, K, M,
    LIBXSMM_DATATYPE_F64, LIBXSMM_DATATYPE_F64, LIBXSMM_DATATYPE_F64, LIBXSMM_DATATYPE_F64);
  libxsmm_gemmfunction kernel;
  libxsmm_gemm_param param = { 0 };

  for (i = 0; i < M * K; ++i) a[i] = 1.0 + i;
  for (i = 0; i < K * N; ++i) b[i] = 2.0 - i;
  for (j = 0; j < N; ++j) {
    for (i = 0; i < M; ++i) {
      c[j * M + i] = ref[j * M + i] = 1.0;
      for (l = 0; l < K; ++l) ref[j * M + i] += a[l * M + i] * b[j * K + l];
    }
  }

  kernel = libxsmm_dispatch_gemm(shape, LIBXSMM_GEMM_FLAG_NONE, LIBXSMM_GEMM_PREFETCH_NONE);
  if (NULL == kernel) {
    fprintf(stderr, "no kernel generated\n");
    return 1;
  }
  param.a.primary = a;
  param.b.primary = b;
  param.c.primary = c;
  kernel(&param);

  for (i = 0; i < M * N; ++i) {
    if (fabs(c[i] - ref[i]) > 1e-9) {
      fprintf(stderr, "mismatch at %d: %g != %g\n", i, c[i], ref[i]);
      return 1;
    }
  }
  printf("C test passed\n");
  return 0;
}
