(module
  (memory (export "mem") 2)

  (global $lineBreak i32 (i32.const 10))
  (global $vertical i32 (i32.const 124))
  (global $horizontal i32 (i32.const 95))
  (global $zero i32 (i32.const 48))
  (global $unknown i32 (i32.const 63))
  (global $comma i32 (i32.const 44))

  ;;
  ;; Match an 18-bit signature to an ASCII character for a digit
  ;;
  (func $match_digit (param $sig i32) (result i32)
    ;; 0: 51374
    (if (i32.eq (local.get $sig) (i32.const 51374)) (then (return (i32.const 48))))
    ;; 1: 130
    (if (i32.eq (local.get $sig) (i32.const 130)) (then (return (i32.const 49))))
    ;; 2: 50092
    (if (i32.eq (local.get $sig) (i32.const 50092)) (then (return (i32.const 50))))
    ;; 3: 50062
    (if (i32.eq (local.get $sig) (i32.const 50062)) (then (return (i32.const 51))))
    ;; 4: 2946
    (if (i32.eq (local.get $sig) (i32.const 2946)) (then (return (i32.const 52))))
    ;; 5: 51982
    (if (i32.eq (local.get $sig) (i32.const 51982)) (then (return (i32.const 53))))
    ;; 6: 52014
    (if (i32.eq (local.get $sig) (i32.const 52014)) (then (return (i32.const 54))))
    ;; 7: 49282
    (if (i32.eq (local.get $sig) (i32.const 49282)) (then (return (i32.const 55))))
    ;; 8: 52142
    (if (i32.eq (local.get $sig) (i32.const 52142)) (then (return (i32.const 56))))
    ;; 9: 52110
    (if (i32.eq (local.get $sig) (i32.const 52110)) (then (return (i32.const 57))))
    
    ;; ?: Unknown
    (return (i32.const 63))
  )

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
  ;; Converts 7-bit multi-character numbers into a number string
  ;;
  (func (export "convert") (param $inputOffset i32) (param $inputLength i32) (result i32 i32)
    (local $cols i32)
    (local $lines i32)
    (local $outputOffset i32)
    (local $outputLength i32)
    
    (local $line_idx i32)
    (local $col_idx i32)
    (local $row_idx i32)
    (local $box_col_idx i32)
    
    (local $sig i32)
    (local $char_val i32)
    (local $read_addr i32)
    (local $code i32)

    (local.set $outputOffset (i32.const 192))
    (local.set $outputLength (i32.const 0))

    ;; 1. Measure dimensions
    (local.set $cols (call $get_cols (local.get $inputOffset) (local.get $inputLength)))
    (local.set $lines (i32.div_u (i32.add (local.get $inputLength) (i32.const 1)) (i32.add (local.get $cols) (i32.const 1))))

    ;; 2. Validation
    ;; lines must be multiple of 4
    (if (i32.rem_u (local.get $lines) (i32.const 4))
      (then (unreachable))
    )
    ;; cols must be multiple of 3
    (if (i32.rem_u (local.get $cols) (i32.const 3))
      (then (unreachable))
    )

    ;; 3. Loop over blocks of lines (steps of 4)
    (local.set $line_idx (i32.const 0))
    (loop $lines_loop
      (if (i32.ge_u (local.get $line_idx) (local.get $lines))
        (then
          (return (local.get $outputOffset) (local.get $outputLength))
        )
      )

      ;; If not first line block, output comma
      (if (i32.gt_u (local.get $line_idx) (i32.const 0))
        (then
          (i32.store8 (i32.add (local.get $outputOffset) (local.get $outputLength)) (i32.const 44)) ;; comma
          (local.set $outputLength (i32.add (local.get $outputLength) (i32.const 1)))
        )
      )

      ;; 4. Loop over boxes in columns (steps of 3)
      (local.set $col_idx (i32.const 0))
      (loop $cols_loop
        (if (i32.ge_u (local.get $col_idx) (local.get $cols))
          (then
            (local.set $line_idx (i32.add (local.get $line_idx) (i32.const 4)))
            (br $lines_loop)
          )
        )

        ;; Calculate signature for this 3x3 box
        (local.set $sig (i32.const 0))
        
        (local.set $row_idx (i32.const 0))
        (loop $box_rows_loop
          (if (i32.ge_u (local.get $row_idx) (i32.const 3))
            (then
              ;; match digit and write to output
              (local.set $char_val (call $match_digit (local.get $sig)))
              (i32.store8 (i32.add (local.get $outputOffset) (local.get $outputLength)) (local.get $char_val))
              (local.set $outputLength (i32.add (local.get $outputLength) (i32.const 1)))
              
              (local.set $col_idx (i32.add (local.get $col_idx) (i32.const 3)))
              (br $cols_loop)
            )
          )

          (local.set $box_col_idx (i32.const 0))
          (loop $box_cols_loop
            (if (i32.ge_u (local.get $box_col_idx) (i32.const 3))
              (then
                (local.set $row_idx (i32.add (local.get $row_idx) (i32.const 1)))
                (br $box_rows_loop)
              )
            )

            ;; Address = offset + (line_idx + row_idx) * (cols + 1) + (col_idx + box_col_idx)
            (local.set $read_addr 
              (i32.add
                (local.get $inputOffset)
                (i32.add
                  (i32.mul
                    (i32.add (local.get $line_idx) (local.get $row_idx))
                    (i32.add (local.get $cols) (i32.const 1))
                  )
                  (i32.add (local.get $col_idx) (local.get $box_col_idx))
                )
              )
            )

            (local.set $char_val (i32.load8_u (local.get $read_addr)))
            
            ;; Convert char to 2-bit code: (char >> 1) & 3
            ;; ' ' (32) -> 0
            ;; '_' (95) -> 3
            ;; '|' (124) -> 2
            (local.set $code 
              (i32.and 
                (i32.shr_u (local.get $char_val) (i32.const 1)) 
                (i32.const 3)
              )
            )

            ;; sig = (sig << 2) | code
            (local.set $sig (i32.or (i32.shl (local.get $sig) (i32.const 2)) (local.get $code)))

            (local.set $box_col_idx (i32.add (local.get $box_col_idx) (i32.const 1)))
            (br $box_cols_loop)
          )
        )
      )
    )
    (return (local.get $outputOffset) (local.get $outputLength))
  )
)
