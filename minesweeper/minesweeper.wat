(module
  (memory (export "mem") 1)

  ;;
  ;; Get the column length by parsing until newline
  ;;
  (func $get_cols (param $offset i32) (param $len i32) (result i32)
    (local $i i32)
    (local.set $i (i32.const 0))
    (loop $l
      (if (i32.eq (local.get $i) (local.get $len)) (then (return (local.get $i))))
      (if (i32.eq (i32.load8_u (i32.add (local.get $offset) (local.get $i))) (i32.const 10))
        (then (return (local.get $i)))
      )
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)
    )
    (return (local.get $i))
  )

  ;;
  ;; Checks if the character at a 1D offset is a mine '*'
  ;;
  (func $is_mine (param $offset i32) (result i32)
    (if (i32.eq (i32.load8_u (local.get $offset)) (i32.const 42)) ;; '*'
      (then (return (i32.const 1)))
    )
    (return (i32.const 0))
  )

  ;;
  ;; Adds numbers to a minesweeper board.
  ;;
  ;; @param {i32} offset - The offset of the input string in linear memory
  ;; @param {i32} length - The length of the input string in linear memory
  ;;
  ;; @returns {(i32,i32)} - The offset and length of the output string in linear memory
  ;;
  (func (export "annotate") (param $offset i32) (param $length i32) (result i32 i32)
    (local $cols i32)
    (local $rowWidth i32) ;; cols + 1 (for '\n')
    (local $rows i32)
    
    (local $r i32)
    (local $c i32)
    (local $addr i32)
    (local $char i32)
    (local $mines i32)

    ;; If empty string, return immediately
    (if (i32.eq (local.get $length) (i32.const 0))
      (then (return (local.get $offset) (local.get $length)))
    )

    ;; 1. Measure dimensions
    (local.set $cols (call $get_cols (local.get $offset) (local.get $length)))
    ;; If length exactly equals cols, there's no newline. Adjust rowWidth.
    (if (i32.eq (local.get $length) (local.get $cols))
      (then (local.set $rowWidth (local.get $cols)))
      (else (local.set $rowWidth (i32.add (local.get $cols) (i32.const 1))))
    )
    
    ;; Calculate rows
    (local.set $rows (i32.div_u (i32.add (local.get $length) (i32.const 1)) (i32.add (local.get $cols) (i32.const 1))))

    ;; 2. Loop through every row
    (local.set $r (i32.const 0))
    (loop $rows_loop
      (if (i32.ge_u (local.get $r) (local.get $rows))
        (then (return (local.get $offset) (local.get $length)))
      )

      ;; 3. Loop through every col
      (local.set $c (i32.const 0))
      (loop $cols_loop
        (if (i32.ge_u (local.get $c) (local.get $cols))
          (then
            (local.set $r (i32.add (local.get $r) (i32.const 1)))
            (br $rows_loop)
          )
        )

        (local.set $addr (i32.add (local.get $offset) (i32.add (i32.mul (local.get $r) (local.get $rowWidth)) (local.get $c))))
        (local.set $char (i32.load8_u (local.get $addr)))

        ;; If space ' ', count mines
        (if (i32.eq (local.get $char) (i32.const 32)) 
          (then
            (local.set $mines (i32.const 0))

            ;; Top Left
            (if (i32.and (i32.gt_u (local.get $r) (i32.const 0)) (i32.gt_u (local.get $c) (i32.const 0)))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.sub (i32.sub (local.get $addr) (local.get $rowWidth)) (i32.const 1)))))
              )
            )

            ;; Top
            (if (i32.gt_u (local.get $r) (i32.const 0))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.sub (local.get $addr) (local.get $rowWidth)))))
              )
            )

            ;; Top Right
            (if (i32.and (i32.gt_u (local.get $r) (i32.const 0)) (i32.lt_u (local.get $c) (i32.sub (local.get $cols) (i32.const 1))))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.add (i32.sub (local.get $addr) (local.get $rowWidth)) (i32.const 1)))))
              )
            )

            ;; Left
            (if (i32.gt_u (local.get $c) (i32.const 0))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.sub (local.get $addr) (i32.const 1)))))
              )
            )

            ;; Right
            (if (i32.lt_u (local.get $c) (i32.sub (local.get $cols) (i32.const 1)))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.add (local.get $addr) (i32.const 1)))))
              )
            )

            ;; Bottom Left
            (if (i32.and (i32.lt_u (local.get $r) (i32.sub (local.get $rows) (i32.const 1))) (i32.gt_u (local.get $c) (i32.const 0)))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.sub (i32.add (local.get $addr) (local.get $rowWidth)) (i32.const 1)))))
              )
            )

            ;; Bottom
            (if (i32.lt_u (local.get $r) (i32.sub (local.get $rows) (i32.const 1)))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.add (local.get $addr) (local.get $rowWidth)))))
              )
            )

            ;; Bottom Right
            (if (i32.and (i32.lt_u (local.get $r) (i32.sub (local.get $rows) (i32.const 1))) (i32.lt_u (local.get $c) (i32.sub (local.get $cols) (i32.const 1))))
              (then
                (local.set $mines (i32.add (local.get $mines) (call $is_mine (i32.add (i32.add (local.get $addr) (local.get $rowWidth)) (i32.const 1)))))
              )
            )

            ;; Write mine count if > 0
            (if (i32.gt_u (local.get $mines) (i32.const 0))
              (then
                (i32.store8 (local.get $addr) (i32.add (local.get $mines) (i32.const 48)))
              )
            )
          )
        )

        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $cols_loop)
      )
    )
    (return (local.get $offset) (local.get $length))
  )
)
