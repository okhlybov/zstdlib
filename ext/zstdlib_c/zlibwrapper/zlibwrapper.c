/* Additional required wrappers not covered by zstd's zlibwrapper */

#include <zlib.h>

#include "zstd_zlibwrapper.h"

ZEXTERN int ZEXPORT z_inflateSyncPoint OF((z_streamp a))
{
  return inflateSyncPoint(a);
}

ZEXTERN uLong ZEXPORT z_adler32_combine OF((uLong adler1, uLong adler2, z_off_t len2))
{
  return adler32_combine(adler1, adler2, len2);
}

ZEXTERN uLong ZEXPORT z_crc32_combine OF((uLong crc1, uLong crc2, z_off_t len2))
{
  return crc32_combine(crc1, crc2, len2);
}

#ifdef Z_LARGE64
ZEXTERN uLong ZEXPORT z_adler32_combine64 OF((uLong adler1, uLong adler2, z_off64_t len2))
{
  return adler32_combine64(adler1, adler2, len2);
}

ZEXTERN uLong ZEXPORT z_crc32_combine64 OF((uLong crc1, uLong crc2, z_off64_t len2))
{
  return crc32_combine64(crc1, crc2, len2);
}
#endif