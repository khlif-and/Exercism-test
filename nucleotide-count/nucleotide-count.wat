(module
  (memory (export "mem") 1)

  (func (export "countNucleotides") (param $offset i32) (param $length i32) (result i32 i32 i32 i32)
    (local $i i32)
    (local $end i32)
    (local $char i32)
    (local $countA i32)
    (local $countC i32)
    (local $countG i32)
    (local $countT i32)

    (local.set $i   (local.get $offset))
    (local.set $end (i32.add (local.get $offset) (local.get $length)))

    (block $break
      (loop $loop
        (br_if $break (i32.ge_u (local.get $i) (local.get $end)))

        (local.set $char (i32.load8_u (local.get $i)))

        (if (i32.eq (local.get $char) (i32.const 65)) ;; 'A'
          (then (local.set $countA (i32.add (local.get $countA) (i32.const 1))))
        (else (if (i32.eq (local.get $char) (i32.const 67)) ;; 'C'
          (then (local.set $countC (i32.add (local.get $countC) (i32.const 1))))
        (else (if (i32.eq (local.get $char) (i32.const 71)) ;; 'G'
          (then (local.set $countG (i32.add (local.get $countG) (i32.const 1))))
        (else (if (i32.eq (local.get $char) (i32.const 84)) ;; 'T'
          (then (local.set $countT (i32.add (local.get $countT) (i32.const 1))))
        (else
          ;; Invalid character
          (return (i32.const -1) (i32.const -1) (i32.const -1) (i32.const -1))
        ))))))))

        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop)
      )
    )

    (local.get $countA)
    (local.get $countC)
    (local.get $countG)
    (local.get $countT)
  )
)