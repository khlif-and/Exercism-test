(module
  ;; 0 = closed, 1 = open
  (global $isOpen (mut i32) (i32.const 0))
  (global $balance (mut i32) (i32.const 0))

  (func (export "open") (result i32)
    ;; Fail if already open
    (if (i32.eq (global.get $isOpen) (i32.const 1))
      (then (return (i32.const -1)))
    )
    (global.set $isOpen (i32.const 1))
    (global.set $balance (i32.const 0))
    (i32.const 0)
  )

  (func (export "close") (result i32)
    ;; Fail if already closed
    (if (i32.eq (global.get $isOpen) (i32.const 0))
      (then (return (i32.const -1)))
    )
    (global.set $isOpen (i32.const 0))
    (i32.const 0)
  )

  (func (export "deposit") (param $amount i32) (result i32)
    ;; Fail if account is closed
    (if (i32.eq (global.get $isOpen) (i32.const 0))
      (then (return (i32.const -1)))
    )
    ;; Fail if amount is negative or zero
    (if (i32.le_s (local.get $amount) (i32.const 0))
      (then (return (i32.const -2)))
    )
    (global.set $balance (i32.add (global.get $balance) (local.get $amount)))
    (i32.const 0)
  )

  (func (export "withdraw") (param $amount i32) (result i32)
    ;; Fail if account is closed
    (if (i32.eq (global.get $isOpen) (i32.const 0))
      (then (return (i32.const -1)))
    )
    ;; Fail if amount is negative, zero, or exceeds balance
    (if (i32.le_s (local.get $amount) (i32.const 0))
      (then (return (i32.const -2)))
    )
    (if (i32.gt_s (local.get $amount) (global.get $balance))
      (then (return (i32.const -2)))
    )
    (global.set $balance (i32.sub (global.get $balance) (local.get $amount)))
    (i32.const 0)
  )

  (func (export "balance") (result i32)
    ;; Fail if account is closed
    (if (i32.eq (global.get $isOpen) (i32.const 0))
      (then (return (i32.const -1)))
    )
    (global.get $balance)
  )
)