1 i#include <zstd.h>

s/<zlib.h>/<zstd_zlibwrapper.h>/

s/Init_zlib/Init_zstdlib_c/g

s/"\([Zz]\)lib"/"\1stdlib"/g

s/Zlib\(\.\|::\)/Zstdlib\1/g

s/Z_NO_COMPRESSION/Z_BEST_SPEED/g

s/Z_DEFAULT_COMPRESSION/ZSTD_CLEVEL_DEFAULT/g

s/Z_BEST_COMPRESSION/ZSTD_maxCLevel()/g

s/^# define crc32 crc32_z$/# undef crc32\n# define crc32 crc32_z/

s/^# define adler32 adler32_z$/# undef adler32\n# define adler32 adler32_z/

/static const struct zstream_funcs inflate_funcs = {/i \
static int \
zstdlib_inflate(z_streamp strm, int flush) \
{ \
    struct zstream *z = (struct zstream *)((char *)strm - offsetof(struct zstream, stream)); \
    if (ZWRAP_getDecompressionType() != ZWRAP_FORCE_ZLIB && strm->reserved != 0 && strm->avail_in == 0) { \
        if (ZSTREAM_IS_FINISHED(z)) \
            return Z_STREAM_END; \
        if (flush == Z_FINISH) \
            return Z_BUF_ERROR; \
    } \
    return inflate(strm, flush); \
}

s/inflateReset, inflateEnd, inflate,/inflateReset, inflateEnd, zstdlib_inflate,/

/rb_define_const.*"ZLIB_VERSION"/a \
  rb_define_const(mZlib, "ZSTD_VERSION", rb_str_new2(ZSTD_versionString())); \
  rb_define_module_function(mZlib, "zstd_version", rb_zstd_version, 0);

/---.*module.*---/a \
\/* \
 * Document-method: Zstdlib.zstd_version \
 * \
 * Returns the string which represents the version of zstd library. \
 *\/ \
  static VALUE \
  rb_zstd_version(VALUE klass) \
  { \
      return rb_str_new2(ZSTD_versionString()); \
  }
