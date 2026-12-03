require 'test/unit'
require 'zlib'
require 'zstdlib'

class ZstdlibTest < Test::Unit::TestCase

  def test_versions
    assert_equal '1.6.0', Zstdlib::ZSTD_VERSION
    assert_equal '1.6.0', Zstdlib.zstd_version
    assert_equal '1.3.1', Zstdlib::ZLIB_VERSION
    assert_equal '3.2.3', Zstdlib::VERSION
  end

  def test_constants
    assert_equal Zstdlib::BEST_SPEED, Zstdlib::NO_COMPRESSION
    assert_equal 1, Zstdlib::BEST_SPEED
    assert_equal 3, Zstdlib::DEFAULT_COMPRESSION
    assert_equal 22, Zstdlib::BEST_COMPRESSION
    assert_false Zstdlib.const_defined?(:GzipFile)
    assert_false Zstdlib.const_defined?(:GzipReader)
    assert_false Zstdlib.const_defined?(:GzipWriter)
  end

  def test_simple
    hello = %~Hello, Zstd!~
    assert_equal hello, Zstdlib.inflate(Zstdlib.deflate(hello))
  end

  def test_empty_and_binary
    assert_equal '', Zstdlib.inflate(Zstdlib.deflate(''))

    binary = (0..255).to_a.pack('C*') * 16
    compressed = Zstdlib.deflate(binary)
    assert_equal Encoding::ASCII_8BIT, compressed.encoding
    assert_equal binary, Zstdlib.inflate(compressed)
  end

  def test_compression_levels
    payload = 'Zstandard compression level test! ' * 100
    [
      Zstdlib::NO_COMPRESSION,
      Zstdlib::BEST_SPEED,
      Zstdlib::DEFAULT_COMPRESSION,
      19,
      Zstdlib::BEST_COMPRESSION
    ].each do |level|
      compressed = Zstdlib.deflate(payload, level)
      assert_equal payload, Zstdlib.inflate(compressed)
    end
  end

  def test_incremental_compress_simple
    out = String.new
    parts = %w[123 456 789]
    zstd = Zstdlib::Deflate.new
    parts.each {|p| out << zstd.deflate(p)}
    out << zstd.finish
    assert_equal parts.join, Zstdlib.inflate(out)
  end

  def test_streaming_flushes_and_reset
    d = Zstdlib::Deflate.new
    out = String.new
    out << d.deflate('hello ', Zstdlib::SYNC_FLUSH)
    out << d.deflate('world!', Zstdlib::FINISH)
    assert_equal 'hello world!', Zstdlib.inflate(out)

    d.reset
    second = d.deflate('again', Zstdlib::FINISH)
    assert_equal 'again', Zstdlib.inflate(second)
  end

  def test_streaming_blocks
    payload = ('block streaming ' * 500).b
    compressed = String.new
    d = Zstdlib::Deflate.new
    d.deflate(payload) { |chunk| compressed << chunk }
    d.finish { |chunk| compressed << chunk }

    decompressed = String.new
    i = Zstdlib::Inflate.new
    i.inflate(compressed) { |chunk| decompressed << chunk }
    i.finish { |chunk| decompressed << chunk }
    assert_equal payload, decompressed
  end

  def test_zlib_autodetect_and_raw_inflate
    payload = 'Payload compressed by standard Zlib' * 20
    assert_equal payload, Zstdlib.inflate(Zlib.deflate(payload))

    raw = Zlib::Deflate.new(nil, -Zlib::MAX_WBITS).deflate('raw payload', Zlib::FINISH)
    assert_equal 'raw payload', Zstdlib::Inflate.new(-Zstdlib::MAX_WBITS).inflate(raw)
  end

  def test_zstd_cli_interop
    zstd_bin = ENV['PATH'].to_s.split(File::PATH_SEPARATOR).map { |dir| File.join(dir, 'zstd') }.find { |p| File.executable?(p) }
    omit('zstd CLI not found in PATH') unless zstd_bin

    payload = "CLI interoperability payload\n" * 50
    compressed = Zstdlib.deflate(payload)
    cli_decompressed = IO.popen([zstd_bin, '-d', '-c'], 'r+b') do |io|
      io.write(compressed)
      io.close_write
      io.read
    end
    assert_equal 0, $?.exitstatus
    assert_equal payload, cli_decompressed

    cli_compressed = IO.popen([zstd_bin, '-c'], 'r+b') do |io|
      io.write(payload)
      io.close_write
      io.read
    end
    assert_equal 0, $?.exitstatus
    assert_equal payload, Zstdlib.inflate(cli_compressed)
  end

  def test_checksums
    a = 'first part '
    b = 'second part'
    ab = a + b

    assert_equal Zlib.crc_table, Zstdlib.crc_table
    assert_equal Zlib.crc32(ab), Zstdlib.crc32(ab)
    assert_equal Zlib.adler32(ab), Zstdlib.adler32(ab)

    c1 = Zstdlib.crc32(a)
    c2 = Zstdlib.crc32(b)
    assert_equal Zstdlib.crc32(ab), Zstdlib.crc32_combine(c1, c2, b.bytesize)

    a1 = Zstdlib.adler32(a)
    a2 = Zstdlib.adler32(b)
    assert_equal Zstdlib.adler32(ab), Zstdlib.adler32_combine(a1, a2, b.bytesize)
  end

  def test_invalid_data_raises_error
    assert_raise(Zstdlib::DataError) do
      Zstdlib.inflate('not valid compressed data at all')
    end
    assert_raise(Zstdlib::BufError) do
      Zstdlib.inflate('')
    end
    truncated = Zstdlib.deflate('hello world ' * 50)[0, 6]
    assert_raise(Zstdlib::BufError) do
      Zstdlib.inflate(truncated)
    end
  end

  def test_ractor_support
    omit('Ractor not defined') unless defined?(Ractor)

    ractor = Ractor.new do
      compressed = Zstdlib.deflate('ractor payload ' * 50)
      Zstdlib.inflate(compressed)
    end
    result = ractor.respond_to?(:value) ? ractor.value : ractor.take
    assert_equal 'ractor payload ' * 50, result
  end

end
