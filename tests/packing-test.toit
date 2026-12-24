import expect show *

import ..src.packing

main:
  test-floats
  test-set-byte-array
  test-read-beyond-size

test-floats:
  [PackingBuffer.be, PackingBuffer.le].do: | packer/PackingBuffer |
    packer.write-float64 3.25
    packer.write-float32 -1.5
    packer.write-float64 -1234.0625
    expect-equals 20 packer.bytes.size
  be := PackingBuffer.be
  be.write-float64 3.25
  be.write-float32 -1.5
  unpacker := UnpackingBuffer.be be.bytes
  expect-equals 3.25 unpacker.read-float64
  expect-equals -1.5 unpacker.read-float32
  le := PackingBuffer.le
  le.write-float64 -1234.0625
  expect-equals -1234.0625 (UnpackingBuffer.le le.bytes).read-float64

test-set-byte-array:
  // The buffer must grow, even though nothing has been written yet.
  packer := PackingBuffer.be --initial-size=2
  data := ByteArray 100: it
  packer.set-byte-array 0 data
  packer.write-byte-array data
  expect-equals data packer.bytes

  packer = PackingBuffer.be
  packer.write-uint32 0
  packer.set-byte-array 1 #[1, 2, 3, 4] 1 3
  expect-equals #[0, 2, 3, 0] packer.bytes

test-read-beyond-size:
  unpacker := UnpackingBuffer.be #[]
  expect-throw "READ_BEYOND_SIZE": unpacker.read-int8
  expect-throw "READ_BEYOND_SIZE": unpacker.read-uint8
  expect-throw "READ_BEYOND_SIZE": unpacker.read-int16
  expect-throw "READ_BEYOND_SIZE": unpacker.read-uint16
