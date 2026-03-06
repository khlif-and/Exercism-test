(module
  (memory (export "mem") 1)

  ;; Store string constants in memory
  (data (i32.const 0)  "One for ")   ;; offset 0, length 8
  (data (i32.const 8)  "you")        ;; offset 8, length 3
  (data (i32.const 11) ", one for me.") ;; offset 11, length 13

  (func (export "twoFer") (param $offset i32) (param $length i32) (result i32 i32)
    (local $out i32)
    (local $i i32)

    ;; Write output starting at byte 256 (safely beyond input buffer 64-191)
    (local.set $out (i32.const 256))

    ;; Copy "One for " (8 bytes)
    (local.set $i (i32.const 0))
    (block $break1
      (loop $loop1
        (br_if $break1 (i32.ge_u (local.get $i) (i32.const 8)))
        (i32.store8
          (i32.add (local.get $out) (local.get $i))
          (i32.load8_u (local.get $i))
        )
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop1)
      )
    )
    (local.set $out (i32.add (local.get $out) (i32.const 8)))

    ;; If length == 0, copy "you" (3 bytes); else copy the provided name
    (if (i32.eqz (local.get $length))
      (then
        (local.set $i (i32.const 0))
        (block $break2
          (loop $loop2
            (br_if $break2 (i32.ge_u (local.get $i) (i32.const 3)))
            (i32.store8
              (i32.add (local.get $out) (local.get $i))
              (i32.load8_u (i32.add (i32.const 8) (local.get $i)))
            )
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $loop2)
          )
        )
        (local.set $out (i32.add (local.get $out) (i32.const 3)))
      )
      (else
        (local.set $i (i32.const 0))
        (block $break3
          (loop $loop3
            (br_if $break3 (i32.ge_u (local.get $i) (local.get $length)))
            (i32.store8
              (i32.add (local.get $out) (local.get $i))
              (i32.load8_u (i32.add (local.get $offset) (local.get $i)))
            )
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $loop3)
          )
        )
        (local.set $out (i32.add (local.get $out) (local.get $length)))
      )
    )

    ;; Copy ", one for me." (13 bytes)
    (local.set $i (i32.const 0))
    (block $break4
      (loop $loop4
        (br_if $break4 (i32.ge_u (local.get $i) (i32.const 13)))
        (i32.store8
          (i32.add (local.get $out) (local.get $i))
          (i32.load8_u (i32.add (i32.const 11) (local.get $i)))
        )
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop4)
      )
    )
    (local.set $out (i32.add (local.get $out) (i32.const 13)))

    ;; Return start offset and total length
    (i32.const 256)
    (i32.sub (local.get $out) (i32.const 256))
  )
)