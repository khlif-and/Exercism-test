(module
  ;;
  ;; adds two complex numbers
  ;;
  ;; @param $realA {f64} - the real part of the first number
  ;; @param $imagA {f64} - the imaginary part of the first number
  ;; @param $realB {f64} - the real part of the second number
  ;; @param $imagB {f64} - the imaginary part of the second number
  ;;
  ;; @returns {(f64,f64)} - the real and imaginary parts of the complex sum
  ;;
  ;; Helper: Taylor series for exp(x)
  (func $my_exp (param $x f64) (result f64)
    (local $sum f64)
    (local $term f64)
    (local $n f64)

    (local.set $sum (f64.const 1.0))
    (local.set $term (f64.const 1.0))
    (local.set $n (f64.const 1.0))

    (loop $l
      (if (f64.lt (local.get $n) (f64.const 27.0))
        (then
          ;; term = term * x / n
          (local.set $term (f64.div (f64.mul (local.get $term) (local.get $x)) (local.get $n)))
          ;; sum = sum + term
          (local.set $sum (f64.add (local.get $sum) (local.get $term)))
          
          (local.set $n (f64.add (local.get $n) (f64.const 1.0)))
          (br $l)
        )
      )
    )
    (return (local.get $sum))
  )

  ;; Helper: Taylor series for sin(x)
  (func $my_sin (param $x f64) (result f64)
    (local $sum f64)
    (local $term f64)
    (local $x_sq f64)
    (local $n f64)

    (local.set $sum (local.get $x))
    (local.set $term (local.get $x))
    (local.set $x_sq (f64.neg (f64.mul (local.get $x) (local.get $x))))
    (local.set $n (f64.const 1.0))

    (loop $l
      (if (f64.lt (local.get $n) (f64.const 14.0)) ;; 13 iterations ~ 27 terms
        (then
          ;; term = term * (-x^2) / (2n * (2n+1))
          (local.set $term 
            (f64.div 
              (f64.mul (local.get $term) (local.get $x_sq)) 
              (f64.mul 
                (f64.mul (local.get $n) (f64.const 2.0)) 
                (f64.add (f64.mul (local.get $n) (f64.const 2.0)) (f64.const 1.0))
              )
            )
          )
          ;; sum = sum + term
          (local.set $sum (f64.add (local.get $sum) (local.get $term)))
          
          (local.set $n (f64.add (local.get $n) (f64.const 1.0)))
          (br $l)
        )
      )
    )
    (return (local.get $sum))
  )

  ;; Helper: Taylor series for cos(x)
  (func $my_cos (param $x f64) (result f64)
    (local $sum f64)
    (local $term f64)
    (local $x_sq f64)
    (local $n f64)

    (local.set $sum (f64.const 1.0))
    (local.set $term (f64.const 1.0))
    (local.set $x_sq (f64.neg (f64.mul (local.get $x) (local.get $x))))
    (local.set $n (f64.const 1.0))

    (loop $l
      (if (f64.lt (local.get $n) (f64.const 14.0)) ;; 13 iterations ~ 26 terms
        (then
          ;; term = term * (-x^2) / ((2n-1) * 2n)
          (local.set $term 
            (f64.div 
              (f64.mul (local.get $term) (local.get $x_sq)) 
              (f64.mul 
                (f64.sub (f64.mul (local.get $n) (f64.const 2.0)) (f64.const 1.0))
                (f64.mul (local.get $n) (f64.const 2.0)) 
              )
            )
          )
          ;; sum = sum + term
          (local.set $sum (f64.add (local.get $sum) (local.get $term)))
          
          (local.set $n (f64.add (local.get $n) (f64.const 1.0)))
          (br $l)
        )
      )
    )
    (return (local.get $sum))
  )

  ;;
  ;; adds two complex numbers
  ;;
  (func (export "add") (param $realA f64) (param $imagA f64) (param $realB f64) (param $imagB f64) (result f64 f64)
    (f64.add (local.get $realA) (local.get $realB))
    (f64.add (local.get $imagA) (local.get $imagB))
  )

  ;;
  ;; subtracts two complex numbers
  ;;
  (func (export "sub") (param $realA f64) (param $imagA f64) (param $realB f64) (param $imagB f64) (result f64 f64)
    (f64.sub (local.get $realA) (local.get $realB))
    (f64.sub (local.get $imagA) (local.get $imagB))
  )

  ;;
  ;; multiplicates two complex numbers
  ;;
  (func (export "mul") (param $realA f64) (param $imagA f64) (param $realB f64) (param $imagB f64) (result f64 f64)
    (f64.sub 
      (f64.mul (local.get $realA) (local.get $realB)) 
      (f64.mul (local.get $imagA) (local.get $imagB))
    )
    (f64.add 
      (f64.mul (local.get $imagA) (local.get $realB)) 
      (f64.mul (local.get $realA) (local.get $imagB))
    )
  )

  ;;
  ;; divides two complex numbers
  ;;
  (func (export "div") (param $realA f64) (param $imagA f64) (param $realB f64) (param $imagB f64) (result f64 f64)
    (local $den f64)
    ;; den = c^2 + d^2
    (local.set $den 
      (f64.add 
        (f64.mul (local.get $realB) (local.get $realB)) 
        (f64.mul (local.get $imagB) (local.get $imagB))
      )
    )

    (f64.div 
      (f64.add 
        (f64.mul (local.get $realA) (local.get $realB)) 
        (f64.mul (local.get $imagA) (local.get $imagB))
      ) 
      (local.get $den)
    )
    (f64.div 
      (f64.sub 
        (f64.mul (local.get $imagA) (local.get $realB)) 
        (f64.mul (local.get $realA) (local.get $imagB))
      )
      (local.get $den)
    )
  )

  ;;
  ;; returns the absolute of a complex number
  ;;
  (func (export "abs") (param $real f64) (param $imag f64) (result f64)
    (f64.sqrt 
      (f64.add 
        (f64.mul (local.get $real) (local.get $real)) 
        (f64.mul (local.get $imag) (local.get $imag))
      )
    )
  )

  ;;
  ;; returns the conjugate of a complex number
  ;;
  (func (export "conj") (param $real f64) (param $imag f64) (result f64 f64)
    (local.get $real)
    (f64.neg (local.get $imag))
  )

  ;;
  ;; returns the exponentiation of a complex number
  ;; e^(a + b*i) = e^a * (cos(b) + sin(b)*i)
  ;;
  (func (export "exp") (param $real f64) (param $imag f64) (result f64 f64)
    (local $ea f64)
    (local.set $ea (call $my_exp (local.get $real)))
    
    (f64.mul (local.get $ea) (call $my_cos (local.get $imag)))
    (f64.mul (local.get $ea) (call $my_sin (local.get $imag)))
  )
)
