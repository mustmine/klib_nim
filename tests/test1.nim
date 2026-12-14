import std/unittest
import klib_nim/kthread
import klib_nim/kalloc

test "kt_for squares all works with multiple threads":
  var values = [1, 2, 3, 4, 5, 6]

  proc square(data: pointer, index: clong, threadId: cint) {.cdecl.} =
    var arr = cast[ptr array[6, int]](data)
    arr[][index.int] = arr[][index.int] * arr[][index.int]

  kt_for(3, cast[ptr KtForFn](square), values.addr, values.len.clong)
  check values == [1, 4, 9, 16, 25, 36]

test "kt_for handles one thread and no works":
  var calls = 0

  proc increment(data: pointer, index: clong, threadId: cint) {.cdecl.} =
    var count = cast[ptr int](data)
    inc count[]

  kt_for(1, cast[ptr KtForFn](increment), calls.addr, 0)
  check calls == 0

  kt_for(1, cast[ptr KtForFn](increment), calls.addr, 5)
  check calls == 5

test "kt_forpool initializes, processes, and destroys":
  var values = [2, 3, 4, 5]

  proc doubleValue(data: pointer, index: clong, threadId: cint) {.cdecl.} =
    var arr = cast[ptr array[4, int]](data)
    arr[][index.int] *= 2

  let pool = kt_forpool_init(2)
  check not pool.isNil
  kt_forpool(pool, cast[ptr KtForFn](doubleValue), values.addr, values.len.clong)
  check values == [4, 6, 8, 10]
  kt_forpool_destroy(pool)

test "kalloc allocates, reallocates, relocates, and frees memory":
  let km = km_init()
  check not km.isNil

  let first = kmalloc(km, csize_t(sizeof(int)))
  check not first.isNil
  cast[ptr int](first)[] = 42
  check cast[ptr int](first)[] == 42

  let resized = krealloc(km, first, csize_t(sizeof(int) * 2))
  check not resized.isNil
  check cast[ptr array[2, int]](resized)[0] == 42

  let zeroed = kcalloc(km, 3, csize_t(sizeof(int)))
  check not zeroed.isNil
  let zeroedArray = cast[ptr array[3, int]](zeroed)
  check zeroedArray[] == [0, 0, 0]

  kfree(km, resized)
  kfree(km, zeroed)

  var stats: km_stat_t
  km_stat(km, stats.addr)

  km_destroy(km)
