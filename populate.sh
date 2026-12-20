#!/usr/bin/env bash

## SPDX-License-Identifier: MIT

mkdir -p fuzzers/analyzeload_fuzzer

gcc generate_analyze_seeds.c `pkg-config vips --cflags --libs`
./a.out fuzzers/analyzeload_fuzzer
rm -f a.out

cd seeds/
mkdir -p {ppm,vips}

printf 'P1\n1 1\n1' > ppm/min_uchar.pbm
printf 'P1\n1 1\n0' > ppm/max_uchar.pbm
printf 'P3\n1 1\n255\n255 255 255' > ppm/max_uchar.ppm

printf 'P5\n1 1\n65535\n\x7F\xFF' > ppm/max_short.ppm
printf 'P5\n1 1\n65535\n\xFF\xFF' > ppm/max_ushort.pgm

printf 'P5\n1 1\n65536\n\x7F\xFF\xFF\xFF' > ppm/max_int.ppm
printf 'P5\n1 1\n65536\n\xFF\xFF\xFF\xFF' > ppm/max_uint.ppm

printf 'Pf\n1 1\n-1.0\n\xFF\xFF\x7F\xFF' > ppm/min_float.pfm
printf 'Pf\n1 1\n-1.0\n\xFF\xFF\x7F\x7F' > ppm/max_float.pfm

printf 'Pf\n1 1\n-1.0\n\x00\x00\xC0\x7F' > ppm/nan.pfm
printf 'Pf\n1 1\n-1.0\n\x00\x00\xC0\xFF' > ppm/neg_nan.pfm

vips black x.v 1 1

for format in uchar char ushort short uint int; do
  case $format in
    uchar|ushort|uint) min=0; max=-1 ;;
    char)  min=-128; max=127 ;;
    short) min=-32768; max=32767 ;;
    int)   min=-2147483648; max=2147483647 ;;
  esac

  vips cast x.v x2.v $format
  vips boolean_const x2.v vips/min_$format.v[keep=none] eor -- $min
  vips boolean_const x2.v vips/max_$format.v[keep=none] eor -- $max
done

for format in float complex double dpcomplex; do
  case $format in
    float|complex) max=3.4028234663852886e38 ;;
    double|dpcomplex) max=1.7976931348623157e308 ;;
  esac

  vips cast x.v x2.v $format
  vips linear x2.v vips/min_$format.v[keep=none] -- 0 -$max
  vips linear x2.v vips/max_$format.v[keep=none] -- 0 $max
done

rm -f x.v x2.v
