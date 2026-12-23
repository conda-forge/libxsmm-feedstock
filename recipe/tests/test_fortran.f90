! Generate a small DGEMM kernel and compare it with MATMUL.
program test_fortran
  use :: libxsmm, only: libxsmm_blasint_kind, libxsmm_dmmfunction, &
                        libxsmm_dmmdispatch, libxsmm_dmmcall, libxsmm_available
  implicit none
  integer, parameter :: dp = kind(0d0)
  integer(libxsmm_blasint_kind), parameter :: m = 13, n = 5, k = 7
  real(dp) :: a(m, k), b(k, n), c(m, n), ref(m, n)
  type(libxsmm_dmmfunction) :: kernel
  integer :: i, j

  do j = 1, k
    do i = 1, m
      a(i, j) = real(i + j, dp)
    end do
  end do
  do j = 1, n
    do i = 1, k
      b(i, j) = real(i - 2*j, dp)
    end do
  end do
  c = 1.0_dp
  ref = c + matmul(a, b)

  call libxsmm_dmmdispatch(kernel, m, n, k, alpha=1.0_dp, beta=1.0_dp)
  if (.not. libxsmm_available(kernel)) error stop "no kernel generated"
  call libxsmm_dmmcall(kernel, a, b, c)

  if (maxval(abs(c - ref)) > 1.0e-9_dp) error stop "result mismatch"
  print '(a)', "Fortran test passed"
end program test_fortran
