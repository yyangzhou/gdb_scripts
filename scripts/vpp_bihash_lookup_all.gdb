set confirm off

define bihash__vec_len
  if $argc != 1
    printf "usage: bihash__vec_len <vec_pointer>\n"
  else
    if $arg0 == 0
      printf "0\n"
    else
      printf "%lu\n", ((vec_header_t *)$arg0)[-1].len
    end
  end
end

define bihash8_8_lookup
  if $argc != 2
    printf "usage: bihash8_8_lookup <clib_bihash_8_8_t*> <clib_bihash_kv_8_8_t*>\n"
  else
    set $hash = clib_bihash_hash_8_8((clib_bihash_kv_8_8_t *)$arg1)
    bihash8_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash8_8_lookup
Manual npp normal bihash lookup for 8_8.
Usage: bihash8_8_lookup <clib_bihash_8_8_t*> <clib_bihash_kv_8_8_t*>
If gdb cannot call clib_bihash_hash_8_8 because it was inlined, use bihash8_8_lookup_hash and pass a known hash.
end

define bihash8_8_lookup_hash
  if $argc != 3
    printf "usage: bihash8_8_lookup_hash <clib_bihash_8_8_t*> <clib_bihash_kv_8_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_8_8_t *)$arg0
    set $kv = (clib_bihash_kv_8_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[8_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_8_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key=0x%lx value=0x%lx", $i, $v->kvp[$i].key, $v->kvp[$i].value
            if $v->kvp[$i].key == $kv->key
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash8_8_lookup_hash
Manual npp normal bihash lookup for 8_8 with caller-provided hash.
Usage: bihash8_8_lookup_hash <clib_bihash_8_8_t*> <clib_bihash_kv_8_8_t*> <hash>
end

define bihash8_8_stats_lookup
  if $argc != 2
    printf "usage: bihash8_8_stats_lookup <clib_bihash_8_8_stats_t*> <clib_bihash_kv_8_8_stats_t*>\n"
  else
    set $hash = clib_bihash_hash_8_8_stats((clib_bihash_kv_8_8_stats_t *)$arg1)
    bihash8_8_stats_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash8_8_stats_lookup
Manual npp normal bihash lookup for 8_8_stats.
Usage: bihash8_8_stats_lookup <clib_bihash_8_8_stats_t*> <clib_bihash_kv_8_8_stats_t*>
If gdb cannot call clib_bihash_hash_8_8_stats because it was inlined, use bihash8_8_stats_lookup_hash and pass a known hash.
end

define bihash8_8_stats_lookup_hash
  if $argc != 3
    printf "usage: bihash8_8_stats_lookup_hash <clib_bihash_8_8_stats_t*> <clib_bihash_kv_8_8_stats_t*> <hash>\n"
  else
    set $h = (clib_bihash_8_8_stats_t *)$arg0
    set $kv = (clib_bihash_kv_8_8_stats_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[8_8_stats] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_8_8_stats_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key=0x%lx value=0x%lx", $i, $v->kvp[$i].key, $v->kvp[$i].value
            if $v->kvp[$i].key == $kv->key
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash8_8_stats_lookup_hash
Manual npp normal bihash lookup for 8_8_stats with caller-provided hash.
Usage: bihash8_8_stats_lookup_hash <clib_bihash_8_8_stats_t*> <clib_bihash_kv_8_8_stats_t*> <hash>
end

define bihash16_8_lookup
  if $argc != 2
    printf "usage: bihash16_8_lookup <clib_bihash_16_8_t*> <clib_bihash_kv_16_8_t*>\n"
  else
    set $hash = clib_bihash_hash_16_8((clib_bihash_kv_16_8_t *)$arg1)
    bihash16_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash16_8_lookup
Manual npp normal bihash lookup for 16_8.
Usage: bihash16_8_lookup <clib_bihash_16_8_t*> <clib_bihash_kv_16_8_t*>
If gdb cannot call clib_bihash_hash_16_8 because it was inlined, use bihash16_8_lookup_hash and pass a known hash.
end

define bihash16_8_lookup_hash
  if $argc != 3
    printf "usage: bihash16_8_lookup_hash <clib_bihash_16_8_t*> <clib_bihash_kv_16_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_16_8_t *)$arg0
    set $kv = (clib_bihash_kv_16_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[16_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_16_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key={0x%lx,0x%lx} value=0x%lx", $i, $v->kvp[$i].key[0], $v->kvp[$i].key[1], $v->kvp[$i].value
            if $v->kvp[$i].key[0] == $kv->key[0] && $v->kvp[$i].key[1] == $kv->key[1]
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash16_8_lookup_hash
Manual npp normal bihash lookup for 16_8 with caller-provided hash.
Usage: bihash16_8_lookup_hash <clib_bihash_16_8_t*> <clib_bihash_kv_16_8_t*> <hash>
end

define bihash16_8_32_lookup
  if $argc != 2
    printf "usage: bihash16_8_32_lookup <clib_bihash_16_8_32_t*> <clib_bihash_kv_16_8_32_t*>\n"
  else
    set $hash = clib_bihash_hash_16_8_32((clib_bihash_kv_16_8_32_t *)$arg1)
    bihash16_8_32_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash16_8_32_lookup
Manual npp normal bihash lookup for 16_8_32.
Usage: bihash16_8_32_lookup <clib_bihash_16_8_32_t*> <clib_bihash_kv_16_8_32_t*>
If gdb cannot call clib_bihash_hash_16_8_32 because it was inlined, use bihash16_8_32_lookup_hash and pass a known hash.
end

define bihash16_8_32_lookup_hash
  if $argc != 3
    printf "usage: bihash16_8_32_lookup_hash <clib_bihash_16_8_32_t*> <clib_bihash_kv_16_8_32_t*> <hash>\n"
  else
    set $h = (clib_bihash_16_8_32_t *)$arg0
    set $kv = (clib_bihash_kv_16_8_32_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[16_8_32] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_16_8_32_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key={0x%lx,0x%lx} value=0x%lx", $i, $v->kvp[$i].key[0], $v->kvp[$i].key[1], $v->kvp[$i].value
            if $v->kvp[$i].key[0] == $kv->key[0] && $v->kvp[$i].key[1] == $kv->key[1]
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash16_8_32_lookup_hash
Manual npp normal bihash lookup for 16_8_32 with caller-provided hash.
Usage: bihash16_8_32_lookup_hash <clib_bihash_16_8_32_t*> <clib_bihash_kv_16_8_32_t*> <hash>
end

define bihash24_8_lookup
  if $argc != 2
    printf "usage: bihash24_8_lookup <clib_bihash_24_8_t*> <clib_bihash_kv_24_8_t*>\n"
  else
    set $hash = clib_bihash_hash_24_8((clib_bihash_kv_24_8_t *)$arg1)
    bihash24_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash24_8_lookup
Manual npp normal bihash lookup for 24_8.
Usage: bihash24_8_lookup <clib_bihash_24_8_t*> <clib_bihash_kv_24_8_t*>
If gdb cannot call clib_bihash_hash_24_8 because it was inlined, use bihash24_8_lookup_hash and pass a known hash.
end

define bihash24_8_lookup_hash
  if $argc != 3
    printf "usage: bihash24_8_lookup_hash <clib_bihash_24_8_t*> <clib_bihash_kv_24_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_24_8_t *)$arg0
    set $kv = (clib_bihash_kv_24_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[24_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_24_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key={0x%lx,0x%lx,0x%lx} value=0x%lx", $i, $v->kvp[$i].key[0], $v->kvp[$i].key[1], $v->kvp[$i].key[2], $v->kvp[$i].value
            if $v->kvp[$i].key[0] == $kv->key[0] && $v->kvp[$i].key[1] == $kv->key[1] && $v->kvp[$i].key[2] == $kv->key[2]
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash24_8_lookup_hash
Manual npp normal bihash lookup for 24_8 with caller-provided hash.
Usage: bihash24_8_lookup_hash <clib_bihash_24_8_t*> <clib_bihash_kv_24_8_t*> <hash>
end

define bihash40_8_lookup
  if $argc != 2
    printf "usage: bihash40_8_lookup <clib_bihash_40_8_t*> <clib_bihash_kv_40_8_t*>\n"
  else
    set $hash = clib_bihash_hash_40_8((clib_bihash_kv_40_8_t *)$arg1)
    bihash40_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash40_8_lookup
Manual npp normal bihash lookup for 40_8.
Usage: bihash40_8_lookup <clib_bihash_40_8_t*> <clib_bihash_kv_40_8_t*>
If gdb cannot call clib_bihash_hash_40_8 because it was inlined, use bihash40_8_lookup_hash and pass a known hash.
end

define bihash40_8_lookup_hash
  if $argc != 3
    printf "usage: bihash40_8_lookup_hash <clib_bihash_40_8_t*> <clib_bihash_kv_40_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_40_8_t *)$arg0
    set $kv = (clib_bihash_kv_40_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[40_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_40_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key={0x%lx,0x%lx,0x%lx,0x%lx,0x%lx} value=0x%lx", $i, $v->kvp[$i].key[0], $v->kvp[$i].key[1], $v->kvp[$i].key[2], $v->kvp[$i].key[3], $v->kvp[$i].key[4], $v->kvp[$i].value
            if $v->kvp[$i].key[0] == $kv->key[0] && $v->kvp[$i].key[1] == $kv->key[1] && $v->kvp[$i].key[2] == $kv->key[2] && $v->kvp[$i].key[3] == $kv->key[3] && $v->kvp[$i].key[4] == $kv->key[4]
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash40_8_lookup_hash
Manual npp normal bihash lookup for 40_8 with caller-provided hash.
Usage: bihash40_8_lookup_hash <clib_bihash_40_8_t*> <clib_bihash_kv_40_8_t*> <hash>
end

define bihash48_8_lookup
  if $argc != 2
    printf "usage: bihash48_8_lookup <clib_bihash_48_8_t*> <clib_bihash_kv_48_8_t*>\n"
  else
    set $hash = clib_bihash_hash_48_8((clib_bihash_kv_48_8_t *)$arg1)
    bihash48_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihash48_8_lookup
Manual npp normal bihash lookup for 48_8.
Usage: bihash48_8_lookup <clib_bihash_48_8_t*> <clib_bihash_kv_48_8_t*>
If gdb cannot call clib_bihash_hash_48_8 because it was inlined, use bihash48_8_lookup_hash and pass a known hash.
end

define bihash48_8_lookup_hash
  if $argc != 3
    printf "usage: bihash48_8_lookup_hash <clib_bihash_48_8_t*> <clib_bihash_kv_48_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_48_8_t *)$arg0
    set $kv = (clib_bihash_kv_48_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[48_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_48_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key={0x%lx,0x%lx,0x%lx,0x%lx,0x%lx,0x%lx} value=0x%lx", $i, $v->kvp[$i].key[0], $v->kvp[$i].key[1], $v->kvp[$i].key[2], $v->kvp[$i].key[3], $v->kvp[$i].key[4], $v->kvp[$i].key[5], $v->kvp[$i].value
            if $v->kvp[$i].key[0] == $kv->key[0] && $v->kvp[$i].key[1] == $kv->key[1] && $v->kvp[$i].key[2] == $kv->key[2] && $v->kvp[$i].key[3] == $kv->key[3] && $v->kvp[$i].key[4] == $kv->key[4] && $v->kvp[$i].key[5] == $kv->key[5]
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihash48_8_lookup_hash
Manual npp normal bihash lookup for 48_8 with caller-provided hash.
Usage: bihash48_8_lookup_hash <clib_bihash_48_8_t*> <clib_bihash_kv_48_8_t*> <hash>
end

define bihashvec8_8_lookup
  if $argc != 2
    printf "usage: bihashvec8_8_lookup <clib_bihash_vec8_8_t*> <clib_bihash_kv_vec8_8_t*>\n"
  else
    set $hash = clib_bihash_hash_vec8_8((clib_bihash_kv_vec8_8_t *)$arg1)
    bihashvec8_8_lookup_hash $arg0 $arg1 $hash
  end
end

document bihashvec8_8_lookup
Manual npp normal bihash lookup for vec8_8.
Usage: bihashvec8_8_lookup <clib_bihash_vec8_8_t*> <clib_bihash_kv_vec8_8_t*>
If gdb cannot call clib_bihash_hash_vec8_8 because it was inlined, use bihashvec8_8_lookup_hash and pass a known hash.
end

define bihashvec8_8_lookup_hash
  if $argc != 3
    printf "usage: bihashvec8_8_lookup_hash <clib_bihash_vec8_8_t*> <clib_bihash_kv_vec8_8_t*> <hash>\n"
  else
    set $h = (clib_bihash_vec8_8_t *)$arg0
    set $kv = (clib_bihash_kv_vec8_8_t *)$arg1
    set $hash = (unsigned long long)$arg2
    set $bucket_index = $hash & ($h->nbuckets - 1)
    set $b = &$h->buckets[$bucket_index]

    printf "[vec8_8] hash=0x%016lx bucket_index=%lu nbuckets=%u log2_nbuckets=%u\n", $hash, $bucket_index, $h->nbuckets, $h->log2_nbuckets
    printf "bucket: as_u64=0x%016lx offset=0x%lx lock=%u linear=%u log2_pages=%u refcnt=%u\n", $b->as_u64, $b->offset, $b->lock, $b->linear_search, $b->log2_pages, $b->refcnt

    if $h->alloc_arena == 0
      printf "hash table alloc_arena is 0\n"
    else
      if $h->instantiated == 0
        printf "hash table is not instantiated\n"
      else
        if $b->offset == 0
          printf "bucket is empty\n"
        else
          set $hash2 = $hash >> $h->log2_nbuckets
          set $vbase = (clib_bihash_value_vec8_8_t *)((char *)$h->alloc_arena + $b->offset)

          if $b->linear_search == 0
            set $page_index = $hash2 & ((1 << $b->log2_pages) - 1)
            set $v = $vbase + $page_index
            set $limit = 4
          else
            set $page_index = 0
            set $v = $vbase
            set $limit = 4 << $b->log2_pages
          end

          printf "hash2=0x%016lx page_index=%lu vbase=%p v=%p limit=%d\n", $hash2, $page_index, $vbase, $v, $limit

          set $i = 0
          set $found = 0
          while $i < $limit
            printf "slot[%d]: key_vec=0x%lx value=0x%lx", $i, $v->kvp[$i].key, $v->kvp[$i].value
            if $v->kvp[$i].key != 0
              printf " key_len=%lu", ((vec_header_t *)$v->kvp[$i].key)[-1].len
            end
            if $v->kvp[$i].key == $kv->key
              printf "  <-- MATCH\n"
              set $found = 1
            else
              printf "\n"
            end
            set $i = $i + 1
          end

          if $found == 0
            printf "not found in selected scan range\n"
          end
        end
      end
    end
  end
end

document bihashvec8_8_lookup_hash
Manual npp normal bihash lookup for vec8_8 with caller-provided hash.
Usage: bihashvec8_8_lookup_hash <clib_bihash_vec8_8_t*> <clib_bihash_kv_vec8_8_t*> <hash>
end

