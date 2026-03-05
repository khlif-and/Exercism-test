(module
  (memory (export "mem") 1)

  ;; Determine the maximum total value that can be carried
  ;;
  ;; @param {i32} itemsCount - The number of items
  ;; @param {i32} capacity - How much weight the knapsack can carry
  ;; @returns {i32} the maximum value
  ;;
  (func (export "maximumValue") (param $itemsCount i32) (param $capacity i32) (result i32)
    (local $dpOffset i32)
    (local $i i32)
    (local $w i32)
    (local $weight i32)
    (local $value i32)
    (local $currentDp i32)
    (local $newDp i32)

    ;; Calculate where to safely start our DP array
    ;; Items take up to 8 bytes each (2x i32), starting at 0.
    ;; So DP array starts at itemOffset * 8.
    (local.set $dpOffset (i32.mul (local.get $itemsCount) (i32.const 8)))

    ;; 1. Initialize DP array with 0s explicitly.
    (local.set $w (i32.const 0))
    (loop $init_loop
      (if (i32.le_u (local.get $w) (local.get $capacity))
        (then
          (i32.store (i32.add (local.get $dpOffset) (i32.mul (local.get $w) (i32.const 4))) (i32.const 0))
          (local.set $w (i32.add (local.get $w) (i32.const 1)))
          (br $init_loop)
        )
      )
    )

    ;; 2. Loop over every item
    (local.set $i (i32.const 0))
    (loop $items_loop
      (if (i32.lt_u (local.get $i) (local.get $itemsCount))
        (then
          ;; Load weight (offset: i * 8)
          (local.set $weight (i32.load (i32.mul (local.get $i) (i32.const 8))))
          ;; Load value  (offset: i * 8 + 4)
          (local.set $value (i32.load (i32.add (i32.mul (local.get $i) (i32.const 8)) (i32.const 4))))

          ;; If weight > capacity, skip this item early
          (if (i32.le_u (local.get $weight) (local.get $capacity))
            (then
              ;; 3. Loop w backwards from capacity down to weight
              (local.set $w (local.get $capacity))
              (loop $capacity_loop
                (if (i32.ge_u (local.get $w) (local.get $weight))
                  (then
                    ;; dp[w] (current max value at this weight)
                    (local.set $currentDp (i32.load (i32.add (local.get $dpOffset) (i32.mul (local.get $w) (i32.const 4)))))
                    
                    ;; value + dp[w - weight] (new value if we include this item)
                    (local.set $newDp 
                      (i32.add 
                        (local.get $value) 
                        (i32.load (i32.add (local.get $dpOffset) (i32.mul (i32.sub (local.get $w) (local.get $weight)) (i32.const 4))))
                      )
                    )

                    ;; dp[w] = max(currentDp, newDp)
                    (if (i32.gt_u (local.get $newDp) (local.get $currentDp))
                      (then
                        (i32.store 
                          (i32.add (local.get $dpOffset) (i32.mul (local.get $w) (i32.const 4))) 
                          (local.get $newDp)
                        )
                      )
                    )

                    (local.set $w (i32.sub (local.get $w) (i32.const 1)))
                    (br $capacity_loop)
                  )
                )
              )
            )
          )

          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $items_loop)
        )
      )
    )

    ;; 4. Return dp[capacity]
    (return (i32.load (i32.add (local.get $dpOffset) (i32.mul (local.get $capacity) (i32.const 4)))))
  )
)