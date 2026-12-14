import os
{.compile: "klib/kalloc.c".}
{.passC: "-I" & currentSourcePath().parentDir().}

type km_stat_t*{.importc: "km_stat_t", header: "klib/kalloc.h".} = object
    capacity*:  csize_t
    available*: csize_t
    n_blocks*:  csize_t
    n_cores*:   csize_t
    largest*:   csize_t

type Kmem_t* = pointer

proc km_init*(): Kmem_t {.cdecl, importc: "km_init", header: "klib/kalloc.h".}
proc km_init2*(parent: Kmem_t, min_core_size: csize_t): Kmem_t {.cdecl, importc: "km_init2", header: "klib/kalloc.h".}
proc km_destroy*(km: Kmem_t) {.cdecl, importc: "km_destroy", header: "klib/kalloc.h".}
proc kmalloc*(km: Kmem_t, size: csize_t):pointer {.cdecl, importc: "kmalloc", header: "klib/kalloc.h".}
proc krealloc*(km: Kmem_t, src: pointer, size: csize_t):pointer {.cdecl, importc: "krealloc", header: "klib/kalloc.h".}
proc krelocate*(km: Kmem_t, src: pointer, n_bytes: csize_t):pointer {.cdecl, importc: "krelocate", header: "klib/kalloc.h".}
proc kcalloc*(km: Kmem_t, count: csize_t, size: csize_t): pointer {.cdecl, importc: "kcalloc", header: "klib/kalloc.h".}
proc kfree*(km: Kmem_t, src: pointer) {.cdecl, importc: "kfree", header: "klib/kalloc.h".}
proc km_stat*(km: Kmem_t, stat: ptr km_stat_t) {.cdecl, importc: "km_stat", header: "klib/kalloc.h".}
proc km_stat_print*(km: Kmem_t) {.cdecl, importc: "km_stat_print", header: "klib/kalloc.h".}