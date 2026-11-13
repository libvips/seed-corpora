# seed-corpora

## Directory organization

```console
$ tree -L 2 -d --noreport .
.
├── afl-testcases	# Imported AFL test corpora
│   ├── gif
│   ├── gif_im
│   ├── jpeg
│   ├── jpeg_turbo
│   ├── png
│   ├── tiff
│   └── webp
├── fuzzers		# Fuzzer-specific seed inputs
│   ├── analyzeload_fuzzer
│   ├── generic_buffer_with_args_fuzzer
│   └── vips_fuzzer
├── regressions		# Shared regression test cases
└── seeds		# Format-specific seed images
    ├── ppm
    └── vips
```
