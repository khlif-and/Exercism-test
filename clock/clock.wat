(module
  (memory (export "mem") 1)

  (func $normalize (param $totalMinutes i32) (result i32 i32)
    (local $wrapped i32)
    (local.set $wrapped (i32.rem_s (local.get $totalMinutes) (i32.const 1440)))
    (if (i32.lt_s (local.get $wrapped) (i32.const 0))
      (then (local.set $wrapped (i32.add (local.get $wrapped) (i32.const 1440))))
    )
    (i32.div_s (local.get $wrapped) (i32.const 60))
    (i32.rem_s (local.get $wrapped) (i32.const 60))
  )

  ;; Convert (hour, minute) → total normalized minutes
  (func $toNormalized (param $hour i32) (param $minute i32) (result i32 i32)
    (call $normalize
      (i32.add
        (i32.mul (local.get $hour) (i32.const 60))
        (local.get $minute)))
  )

  (func (export "plus") (param $hour i32) (param $minute i32) (param $increase i32) (result i32 i32)
    (call $normalize
      (i32.add
        (i32.add
          (i32.mul (local.get $hour) (i32.const 60))
          (local.get $minute))
        (local.get $increase)))
  )

  (func (export "minus") (param $hour i32) (param $minute i32) (param $decrease i32) (result i32 i32)
    (call $normalize
      (i32.sub
        (i32.add
          (i32.mul (local.get $hour) (i32.const 60))
          (local.get $minute))
        (local.get $decrease)))
  )

  (func $writeTwoDigits (param $addr i32) (param $value i32)
    (i32.store8 (local.get $addr)
      (i32.add (i32.div_u (local.get $value) (i32.const 10)) (i32.const 48)))
    (i32.store8 (i32.add (local.get $addr) (i32.const 1))
      (i32.add (i32.rem_u (local.get $value) (i32.const 10)) (i32.const 48)))
  )

  (func (export "toString") (param $hour i32) (param $minute i32) (result i32 i32)
    (local $normHour i32)
    (local $normMinute i32)
    (call $toNormalized (local.get $hour) (local.get $minute))
    (local.set $normMinute)
    (local.set $normHour)
    (call $writeTwoDigits (i32.const 256) (local.get $normHour))
    (i32.store8 (i32.const 258) (i32.const 58))
    (call $writeTwoDigits (i32.const 259) (local.get $normMinute))
    (i32.const 256) (i32.const 5)
  )

  (func (export "equals")
    (param $hourA i32) (param $minuteA i32)
    (param $hourB i32) (param $minuteB i32) (result i32)
    (local $normHourA i32)
    (local $normMinuteA i32)
    (local $normHourB i32)
    (local $normMinuteB i32)
    (call $toNormalized (local.get $hourA) (local.get $minuteA))
    (local.set $normMinuteA)
    (local.set $normHourA)
    (call $toNormalized (local.get $hourB) (local.get $minuteB))
    (local.set $normMinuteB)
    (local.set $normHourB)
    (i32.and
      (i32.eq (local.get $normHourA) (local.get $normHourB))
      (i32.eq (local.get $normMinuteA) (local.get $normMinuteB))
    )
  )
)