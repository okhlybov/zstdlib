#!/usr/bin/env ruby

require 'mkmf'
require 'fileutils'

include RbConfig
include FileUtils

ZSTD_VERSION = '1.6.0'
ZLIB_VERSION = '1.4'

RB_VERSION = Gem::Version.new("#{CONFIG['MAJOR']}.#{CONFIG['MINOR']}")

# Review requirements with every new zlib module release!
ZMOD_VERSION = if RB_VERSION >= Gem::Version.new('4.0') then '4.0'
               elsif RB_VERSION >= Gem::Version.new('3.4') then '3.4'
               else '3.3'
               end

# For cross compiling
ENV['CC'] = RbConfig::CONFIG['CC'] if RbConfig::CONFIG['CC']
ENV['LD'] = RbConfig::CONFIG['LD'] if RbConfig::CONFIG['LD']

root = File.dirname(__FILE__)

zmod = File.expand_path "ruby/zlib-#{ZMOD_VERSION}", root
zlib = File.expand_path "zlib-#{ZLIB_VERSION}", root
zstd = File.expand_path "zstd-#{ZSTD_VERSION}/lib", root
zlibwrapper = File.expand_path "zstd-#{ZSTD_VERSION}/zlibWrapper", root

cp "#{zmod}/zstdlib.c", 'zstdlib.c'

$srcs = ['zstdlib.c']

$CFLAGS += ' -fomit-frame-pointer -O3'
$CPPFLAGS += " -I#{zlib} -I#{zlibwrapper} -I#{zstd}" \
             ' -DZWRAP_USE_ZSTD=1 -DGZIP_SUPPORT=0' \
             ' -DHAVE_CRC32_COMBINE -DHAVE_ADLER32_COMBINE' \
             ' -DHAVE_TYPE_Z_CRC_T' \
             ' -DHAVE_CRC32_Z -DHAVE_ADLER32_Z -DHAVE_ZLIB_SIZE_T_FUNCS'
have_header('unistd.h')
have_header('stdarg.h')
$LDFLAGS += ' -s' unless /darwin/ =~ CONFIG['target_os']
$LOCAL_LIBS += ' libzlibwrapper.a libz.a libzstd.a'

create_makefile('zstdlib_c')

File.open('Makefile', 'a') do |file|
file << %~

export CC LD AR CFLAGS CPPFLAGS

$(DLLIB) : libz.a libzstd.a libzlibwrapper.a

libzstd.a :
\texport SRCDIR=#{zstd} && mkdir -p zstd && $(MAKE) -C zstd -f #{File.expand_path root}/zstd.mk

libz.a :
\texport SRCDIR=#{zlib} && mkdir -p zlib && $(MAKE) -C zlib -f #{File.expand_path root}/zlib.mk

libzlibwrapper.a :
\texport SRCDIR=#{zlibwrapper} && mkdir -p zlibwrapper && $(MAKE) -C zlibwrapper -f #{File.expand_path root}/zlibwrapper.mk

~
end
