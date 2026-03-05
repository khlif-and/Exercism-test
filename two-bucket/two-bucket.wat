(module
  (func $gcd (param $a i32) (param $b i32) (result i32)
    (local $temp i32)
    (loop $gcdLoop
      (if (local.get $b)
        (then
          (local.set $temp (i32.rem_u (local.get $a) (local.get $b)))
          (local.set $a (local.get $b))
          (local.set $b (local.get $temp))
          (br $gcdLoop)
        )
      )
    )
    (local.get $a)
  )

  ;;
  ;; Get to the goal using two buckets
  ;;
  ;; @param {i32} $bucketOne - capacity of the first bucket
  ;; @param {i32} $bucketTwo - capacity of the second bucket
  ;; @param {i32} $goal - level to achieve by filling / emptying the buckets
  ;; @param {i32} $starterBucket - bucket to start with (1 / 2)
  ;;
  ;; @returns {(i32,i32,i32)} number of moves, winning bucket, level of other bucket;
  ;;                          if unsolvable, make sure moves is -1
  ;;
  (func (export "twoBucket") (param $bucketOne i32) (param $bucketTwo i32)
  (param $goal i32) (param $starterBucket i32) (result i32 i32 i32)
    (local $capA i32)
    (local $capB i32)
    (local $idA i32)
    (local $idB i32)
    (local $a i32)
    (local $b i32)
    (local $moves i32)
    (local $gcdA i32)
    (local $maxCap i32)
    (local $pour i32)
    (local $spaceB i32)

    (if (i32.eq (local.get $starterBucket) (i32.const 1))
      (then
        (local.set $capA (local.get $bucketOne))
        (local.set $capB (local.get $bucketTwo))
        (local.set $idA (i32.const 1))
        (local.set $idB (i32.const 2))
      )
      (else
        (local.set $capA (local.get $bucketTwo))
        (local.set $capB (local.get $bucketOne))
        (local.set $idA (i32.const 2))
        (local.set $idB (i32.const 1))
      )
    )

    (local.set $gcdA (call $gcd (local.get $capA) (local.get $capB)))

    (local.set $maxCap (local.get $capA))
    (if (i32.gt_u (local.get $capB) (local.get $capA))
      (then (local.set $maxCap (local.get $capB)))
    )

    (if (i32.or
          (i32.gt_u (local.get $goal) (local.get $maxCap))
          (i32.rem_u (local.get $goal) (local.get $gcdA))
        )
      (then
        (return (i32.const -1) (i32.const 0) (i32.const 0))
      )
    )

    (if (i32.eq (local.get $capB) (local.get $goal))
      (then
        (if (i32.eq (local.get $capA) (local.get $goal))
          (then
            (return (i32.const 1) (local.get $idA) (i32.const 0))
          )
          (else
            (return (i32.const 2) (local.get $idB) (local.get $capA))
          )
        )
      )
    )

    (local.set $a (local.get $capA))
    (local.set $b (i32.const 0))
    (local.set $moves (i32.const 1))

    (loop $simLoop
      (if (i32.eq (local.get $a) (local.get $goal))
        (then
          (return (local.get $moves) (local.get $idA) (local.get $b))
        )
      )
      (if (i32.eq (local.get $b) (local.get $goal))
        (then
          (return (local.get $moves) (local.get $idB) (local.get $a))
        )
      )

      (if (i32.eq (local.get $b) (local.get $capB))
        (then
          (local.set $b (i32.const 0))
          (local.set $moves (i32.add (local.get $moves) (i32.const 1)))
          (br $simLoop)
        )
      )

      (if (i32.eq (local.get $a) (i32.const 0))
        (then
          (local.set $a (local.get $capA))
          (local.set $moves (i32.add (local.get $moves) (i32.const 1)))
          (br $simLoop)
        )
      )

      (local.set $pour (local.get $a))
      (local.set $spaceB (i32.sub (local.get $capB) (local.get $b)))
      (if (i32.gt_u (local.get $pour) (local.get $spaceB))
        (then
          (local.set $pour (local.get $spaceB))
        )
      )

      (local.set $a (i32.sub (local.get $a) (local.get $pour)))
      (local.set $b (i32.add (local.get $b) (local.get $pour)))
      (local.set $moves (i32.add (local.get $moves) (i32.const 1)))
      (br $simLoop)
    )

    (return (i32.const -1) (i32.const 0) (i32.const 0))
  )
)
