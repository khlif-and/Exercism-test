(module
  (memory (export "mem") 1)

  ;;
  ;; Encode a string using run-length encoding
  ;;
  ;; @param {i32} inputOffset - The offset of the input string in linear memory
  ;; @param {i32} inputLength - The length of the input string in linear memory
  ;;
  ;; @returns {(i32,i32)} - The offset and length of the encoded string in linear memory
  ;;
  (func (export "encode") (param $inputOffset i32) (param $inputLength i32)
    (result i32 i32)
    (local $readPos i32)
    (local $writePos i32)
    (local $endPos i32)
    (local $count i32)
    (local $currChar i32)
    (local $prevChar i32)
    (local $tempCount i32)
    (local $digit i32)
    (local $divisor i32)

    ;; If empty string, return immediately
    (if (i32.eq (local.get $inputLength) (i32.const 0))
      (then
        (return (local.get $inputOffset) (i32.const 0))
      )
    )

    (local.set $readPos (local.get $inputOffset))
    (local.set $writePos (i32.const 320)) ;; Output buffer starts at 320
    (local.set $endPos (i32.add (local.get $inputOffset) (local.get $inputLength)))
    
    ;; Read first character
    (local.set $prevChar (i32.load8_u (local.get $readPos)))
    (local.set $count (i32.const 1))
    (local.set $readPos (i32.add (local.get $readPos) (i32.const 1)))

    (loop $encode_loop
      (if (i32.lt_u (local.get $readPos) (local.get $endPos))
        (then
          (local.set $currChar (i32.load8_u (local.get $readPos)))
          
          (if (i32.eq (local.get $currChar) (local.get $prevChar))
            (then
              (local.set $count (i32.add (local.get $count) (i32.const 1)))
            )
            (else
              ;; Write count if > 1
              (if (i32.gt_u (local.get $count) (i32.const 1))
                (then
                  (local.set $tempCount (local.get $count))
                  (local.set $divisor (i32.const 1))
                  
                  ;; Find highest divisor (10, 100, etc.)
                  (loop $div_loop
                    (if (i32.ge_u (local.get $tempCount) (i32.mul (local.get $divisor) (i32.const 10)))
                      (then
                        (local.set $divisor (i32.mul (local.get $divisor) (i32.const 10)))
                        (br $div_loop)
                      )
                    )
                  )
                  
                  ;; Write digits
                  (loop $write_digits
                    (if (i32.gt_u (local.get $divisor) (i32.const 0))
                      (then
                        (local.set $digit (i32.div_u (local.get $tempCount) (local.get $divisor)))
                        (i32.store8 (local.get $writePos) (i32.add (local.get $digit) (i32.const 48))) ;; '0' is 48
                        (local.set $writePos (i32.add (local.get $writePos) (i32.const 1)))
                        (local.set $tempCount (i32.rem_u (local.get $tempCount) (local.get $divisor)))
                        (local.set $divisor (i32.div_u (local.get $divisor) (i32.const 10)))
                        (br $write_digits)
                      )
                    )
                  )
                )
              )
              
              ;; Write character
              (i32.store8 (local.get $writePos) (local.get $prevChar))
              (local.set $writePos (i32.add (local.get $writePos) (i32.const 1)))
              
              ;; Reset for next run
              (local.set $prevChar (local.get $currChar))
              (local.set $count (i32.const 1))
            )
          )
          
          (local.set $readPos (i32.add (local.get $readPos) (i32.const 1)))
          (br $encode_loop)
        )
      )
    )

    ;; Write last run
    (if (i32.gt_u (local.get $count) (i32.const 1))
      (then
        (local.set $tempCount (local.get $count))
        (local.set $divisor (i32.const 1))
        
        (loop $div_loop_last
          (if (i32.ge_u (local.get $tempCount) (i32.mul (local.get $divisor) (i32.const 10)))
            (then
              (local.set $divisor (i32.mul (local.get $divisor) (i32.const 10)))
              (br $div_loop_last)
            )
          )
        )
        
        (loop $write_digits_last
          (if (i32.gt_u (local.get $divisor) (i32.const 0))
            (then
              (local.set $digit (i32.div_u (local.get $tempCount) (local.get $divisor)))
              (i32.store8 (local.get $writePos) (i32.add (local.get $digit) (i32.const 48)))
              (local.set $writePos (i32.add (local.get $writePos) (i32.const 1)))
              (local.set $tempCount (i32.rem_u (local.get $tempCount) (local.get $divisor)))
              (local.set $divisor (i32.div_u (local.get $divisor) (i32.const 10)))
              (br $write_digits_last)
            )
          )
        )
      )
    )
    (i32.store8 (local.get $writePos) (local.get $prevChar))
    (local.set $writePos (i32.add (local.get $writePos) (i32.const 1)))

    (return (i32.const 320) (i32.sub (local.get $writePos) (i32.const 320)))
  )

  ;;
  ;; Decode a string using run-length encoding
  ;;
  ;; @param {i32} inputOffset - The offset of the string in linear memory
  ;; @param {i32} inputLength - The length of the string in linear memory
  ;;
  ;; returns {(i32,i32)} - The offset and length of the decoded string in linear memory
  ;;
  (func (export "decode") (param $inputOffset i32) (param $inputLength i32)
    (result i32 i32)
    (local $readPos i32)
    (local $writePos i32)
    (local $endPos i32)
    (local $count i32)
    (local $currChar i32)

    ;; If empty string, return immediately
    (if (i32.eq (local.get $inputLength) (i32.const 0))
      (then
        (return (local.get $inputOffset) (i32.const 0))
      )
    )

    (local.set $readPos (local.get $inputOffset))
    (local.set $writePos (i32.const 320))
    (local.set $endPos (i32.add (local.get $inputOffset) (local.get $inputLength)))
    (local.set $count (i32.const 0))

    (loop $decode_loop
      (if (i32.lt_u (local.get $readPos) (local.get $endPos))
        (then
          (local.set $currChar (i32.load8_u (local.get $readPos)))
          
          ;; Check if digit (48 = '0', 57 = '9')
          (if (i32.and (i32.ge_u (local.get $currChar) (i32.const 48)) (i32.le_u (local.get $currChar) (i32.const 57)))
            (then
              (local.set $count (i32.add (i32.mul (local.get $count) (i32.const 10)) (i32.sub (local.get $currChar) (i32.const 48))))
            )
            (else
              ;; If $count is 0, it means 1
              (if (i32.eq (local.get $count) (i32.const 0))
                (then
                  (local.set $count (i32.const 1))
                )
              )
              
              ;; Write character $count times
              (loop $write_loop
                (if (i32.gt_u (local.get $count) (i32.const 0))
                  (then
                    (i32.store8 (local.get $writePos) (local.get $currChar))
                    (local.set $writePos (i32.add (local.get $writePos) (i32.const 1)))
                    (local.set $count (i32.sub (local.get $count) (i32.const 1)))
                    (br $write_loop)
                  )
                )
              )
              
              ;; Reset count for next sequence
              (local.set $count (i32.const 0))
            )
          )
          
          (local.set $readPos (i32.add (local.get $readPos) (i32.const 1)))
          (br $decode_loop)
        )
      )
    )

    (return (i32.const 320) (i32.sub (local.get $writePos) (i32.const 320)))
  )
)
