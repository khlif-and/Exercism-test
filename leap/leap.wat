(module
  (func (export "isLeap") (param $year i32) (result i32)
    (local $div4 i32)
    (local $div100 i32)
    (local $div400 i32)

    (local.set $div4   (i32.eqz (i32.rem_u (local.get $year) (i32.const 4))))
    (local.set $div100 (i32.eqz (i32.rem_u (local.get $year) (i32.const 100))))
    (local.set $div400 (i32.eqz (i32.rem_u (local.get $year) (i32.const 400))))

    ;; Leap if: (div4 AND NOT div100) OR div400
    (i32.or
      (i32.and
        (local.get $div4)
        (i32.xor (local.get $div100) (i32.const 1))
      )
      (local.get $div400)
    )
  )
)