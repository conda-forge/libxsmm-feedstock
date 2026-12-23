cmake_minimum_required(VERSION 3.13)
project(libxsmm_package_test LANGUAGES C Fortran)

find_package(libxsmm CONFIG REQUIRED)

add_executable(test_c test_c.c)
target_link_libraries(test_c PRIVATE libxsmm::libxsmm)

add_executable(test_fortran test_fortran.f90)
target_link_libraries(test_fortran PRIVATE libxsmm::libxsmmf)
