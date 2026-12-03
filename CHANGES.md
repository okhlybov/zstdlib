# 0.16.0

Updated Zstd to `1.6.0`

Updated Zlib to `1.4`

Added support for MRI Ruby version `4.0` and completed Ruby `3.4` extension source

Dropped support for Ruby `< 3.0` (including `2.7`)

Upgraded rake-compiler-dock to `1.12.0`

Fixed `Zstdlib.crc_table` (`HAVE_TYPE_Z_CRC_T`), enabled `crc32_combine` / `adler32_combine` and `size_t` checksum functions, aligned `Zstdlib::NO_COMPRESSION` with `BEST_SPEED`, and disabled `Gzip*` classes (`GZIP_SUPPORT=0`)


# 0.15.0

Updated Zstd to `1.5.7`


# 0.14.0

Added support for MRI Ruby version `3.4`

Upgraded rake-compiler-dock to `1.8.0`


# 0.13.0

Updated Zstd to `1.5.6`

Upgraded rake-compiler-dock to `1.5.0`


# 0.12.0

Updated Zlib to `1.3.1`

Added support for MRI Ruby version `3.3`

Upgraded rake-compiler-dock to `1.4.0`


# 0.11.0

Updated Zstd to `1.5.5`

Added support for MRI Ruby version `3.2`


# 0.10.0

Updated Zlib to `1.2.12`


# 0.9.0

Updated Zstd to `1.5.2`

Added support for MRI Ruby versions `3.0-3.1`

Upgraded rake-compiler-dock to `1.2.0`

Implemented deployment of system-specific compiled gems for for x32/x64 Windows and x64/ARM64 MacOS platforms


# 0.8.0

Zstd version update to `1.5.0`


# 0.7.0

Zstd version update to `1.4.5`


# 0.6.0

Added support for MRI Ruby version `2.7`

Upgraded rake-compiler-dock to `1.0.0`


# 0.5.0

Zstd version update to `1.4.4`


# 0.4.0

Zstd version update to `1.4.3`

Relocated to GitHub.


# 0.3.0

Zstd version update to `1.4.2`


# 0.2.0

Zstd version update to `1.4.0`

Documentation updates.


# 0.1.2

Implemented `Zstdlib::ZSTD_VERSION` constant and `Zstdlib.zstd_version` module method for Zstd version retrieval.
 
Documentation updates.


# 0.1.1

Pick up the most recent compatible source for _zstdlib_ Ruby extension module instead of target Ruby version.

Replaced (most) references to `Zlib` with `Zstdlib` within extractable documentation.

Fixed a few missing methods on Ruby side.

Documentation updates.


# 0.1.0

Initial release.

Zstd version: `1.3.8`

Zlib version: `1.2.11`

Supported MRI Ruby versions: `2.2-2.6`
