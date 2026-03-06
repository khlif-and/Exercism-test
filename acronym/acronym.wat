(module
  (memory (export "mem") 1)

  (func (export "parse") (param $offset i32) (param $length i32) (result i32 i32)
    (local $i i32)
    (local $end i32)
    (local $char i32)
    (local $out i32)
    (local $outStart i32)
    (local $newWord i32)

    (local.set $i       (local.get $offset))
    (local.set $end     (i32.add (local.get $offset) (local.get $length)))
    (local.set $out     (i32.const 256))
    (local.set $outStart (i32.const 256))
    (local.set $newWord (i32.const 1)) ;; start as "beginning of word"

    (block $break
      (loop $loop
        (br_if $break (i32.ge_u (local.get $i) (local.get $end)))

        (local.set $char (i32.load8_u (local.get $i)))

        ;; Space or hyphen → next char starts a new word
        (if (i32.or
              (i32.eq (local.get $char) (i32.const 32))  ;; ' '
              (i32.eq (local.get $char) (i32.const 45))  ;; '-'
            )
          (then (local.set $newWord (i32.const 1)))
          (else
            ;; Check if alphabetic (A-Z or a-z)
            (if (i32.or
                  (i32.and
                    (i32.ge_u (local.get $char) (i32.const 65))
                    (i32.le_u (local.get $char) (i32.const 90)))
                  (i32.and
                    (i32.ge_u (local.get $char) (i32.const 97))
                    (i32.le_u (local.get $char) (i32.const 122)))
                )
              (then
                (if (local.get $newWord)
                  (then
                    ;; Uppercase: if lowercase (a=97), subtract 32
                    (if (i32.ge_u (local.get $char) (i32.const 97))
                      (then
                        (i32.store8 (local.get $out)
                          (i32.sub (local.get $char) (i32.const 32)))
                      )
                      (else
                        (i32.store8 (local.get $out) (local.get $char))
                      )
                    )
                    (local.set $out (i32.add (local.get $out) (i32.const 1)))
                    (local.set $newWord (i32.const 0))
                  )
                )
              )
              ;; Non-alpha, non-separator punctuation: just skip it
            )
          )
        )

        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop)
      )
    )

    (local.get $outStart)
    (i32.sub (local.get $out) (local.get $outStart))
  )
)