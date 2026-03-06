(module
  (func (export "isArmstrongNumber") (param $candidate i32) (result i32)
    (local $temp i32)
    (local $numDigits i32)
    (local $sum i32)
    (local $digit i32)
    (local $power i32)
    (local $i i32)

    ;; --- Step 1: Count the digits ---
    (local.set $temp (local.get $candidate))
    (block $break_count
      (loop $count_loop
        (br_if $break_count (i32.eqz (local.get $temp)))
        (local.set $numDigits (i32.add (local.get $numDigits) (i32.const 1)))
        (local.set $temp (i32.div_u (local.get $temp) (i32.const 10)))
        (br $count_loop)
      )
    )

    ;; --- Step 2: Sum each digit raised to the power of numDigits ---
    (local.set $temp (local.get $candidate))
    (block $break_sum
      (loop $sum_loop
        (br_if $break_sum (i32.eqz (local.get $temp)))

        ;; Extract the last digit
        (local.set $digit (i32.rem_u (local.get $temp) (i32.const 10)))

        ;; Compute digit ^ numDigits
        (local.set $power (i32.const 1))
        (local.set $i (i32.const 0))
        (block $break_pow
          (loop $pow_loop
            (br_if $break_pow (i32.ge_u (local.get $i) (local.get $numDigits)))
            (local.set $power (i32.mul (local.get $power) (local.get $digit)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $pow_loop)
          )
        )

        (local.set $sum (i32.add (local.get $sum) (local.get $power)))
        (local.set $temp (i32.div_u (local.get $temp) (i32.const 10)))
        (br $sum_loop)
      )
    )

    ;; --- Step 3: Return 1 if sum == candidate, else 0 ---
    (i32.eq (local.get $sum) (local.get $candidate))
  )
)