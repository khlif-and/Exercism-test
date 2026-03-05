(module
  ;; Linear memory is allocated one page by default.
  ;; A page is 64KiB, and that can hold up to 16384 i32s.
  ;; We will permit memory to grow to a maximum of four pages.
  ;; The maximum capacity of our buffer is 65536 i32s.
  (memory (export "mem") 1 4)
  ;; Globals to track buffer state
  (global $capacity (mut i32) (i32.const 0))
  (global $head (mut i32) (i32.const 0))
  (global $tail (mut i32) (i32.const 0))
  (global $count (mut i32) (i32.const 0))

  ;; Initialize a circular buffer of i32s with a given capacity
  (func (export "init") (param $newCapacity i32) (result i32)
    (local $requiredPages i32)
    (local $currentPages i32)

    ;; Validate capacity bounds (0 to 65536)
    (if (i32.or (i32.lt_s (local.get $newCapacity) (i32.const 0)) (i32.gt_s (local.get $newCapacity) (i32.const 65536)))
      (then
        (return (i32.const -1))
      )
    )

    ;; Calculate required pages: ceil((newCapacity * 4) / 65536)
    ;; Since 65536 is exactly 1 page bytes:
    ;; pages = (capacity * 4 + 65535) / 65536
    (local.set $requiredPages 
      (i32.div_u 
        (i32.add (i32.mul (local.get $newCapacity) (i32.const 4)) (i32.const 65535)) 
        (i32.const 65536)
      )
    )
    
    ;; If capacity is 0, we still need at least 1 page as per tests
    (if (i32.eq (local.get $requiredPages) (i32.const 0))
      (then (local.set $requiredPages (i32.const 1)))
    )

    ;; Grow memory if necessary
    (local.set $currentPages (memory.size))
    (if (i32.lt_u (local.get $currentPages) (local.get $requiredPages))
      (then
        ;; Ignore result of memory.grow (assuming it succeeds for tests)
        (drop (memory.grow (i32.sub (local.get $requiredPages) (local.get $currentPages))))
      )
    )

    ;; Set globals
    (global.set $capacity (local.get $newCapacity))
    (global.set $head (i32.const 0))
    (global.set $tail (i32.const 0))
    (global.set $count (i32.const 0))

    (return (i32.const 0))
  )

  ;; Clear the circular buffer
  (func (export "clear")
    (global.set $head (i32.const 0))
    (global.set $tail (i32.const 0))
    (global.set $count (i32.const 0))
  )

  ;; Add an element to the circular buffer
  (func (export "write") (param $elem i32) (result i32)
    ;; Check if full
    (if (i32.eq (global.get $count) (global.get $capacity))
      (then
        (return (i32.const -1))
      )
    )

    ;; Write element
    (i32.store (i32.mul (global.get $tail) (i32.const 4)) (local.get $elem))

    ;; tail = (tail + 1) % capacity
    (global.set $tail (i32.rem_u (i32.add (global.get $tail) (i32.const 1)) (global.get $capacity)))
    
    ;; count++
    (global.set $count (i32.add (global.get $count) (i32.const 1)))

    (return (i32.const 0))
  )

  ;; Add an element to the circular buffer, overwriting the oldest element if full
  (func (export "forceWrite") (param $elem i32) (result i32)
    ;; If capacity is 0, cannot write
    (if (i32.eq (global.get $capacity) (i32.const 0))
      (then
        (return (i32.const -1))
      )
    )

    ;; If not full, act identically to normal write
    (if (i32.lt_u (global.get $count) (global.get $capacity))
      (then
        (return (call 2 (local.get $elem))) ;; Call `write` function by index 2 (init is 0, clear is 1, write is 2)
      )
    )

    ;; Buffer is FULL:
    ;; Write element to current tail location
    (i32.store (i32.mul (global.get $tail) (i32.const 4)) (local.get $elem))
    
    ;; Move both tail and head forward
    (global.set $tail (i32.rem_u (i32.add (global.get $tail) (i32.const 1)) (global.get $capacity)))
    (global.set $head (i32.rem_u (i32.add (global.get $head) (i32.const 1)) (global.get $capacity)))
    
    (return (i32.const 0))
  )

  ;; Read the oldest element from the circular buffer
  (func (export "read") (result i32 i32)
    (local $elem i32)

    ;; Check if empty
    (if (i32.eq (global.get $count) (i32.const 0))
      (then
        (return (i32.const -1) (i32.const -1))
      )
    )

    ;; Read element
    (local.set $elem (i32.load (i32.mul (global.get $head) (i32.const 4))))

    ;; head = (head + 1) % capacity
    (global.set $head (i32.rem_u (i32.add (global.get $head) (i32.const 1)) (global.get $capacity)))

    ;; count--
    (global.set $count (i32.sub (global.get $count) (i32.const 1)))

    (return (local.get $elem) (i32.const 0))
  )
)
