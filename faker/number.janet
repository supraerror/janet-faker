(import ./core)

(defn int
  "Random integer in [min, max]. Defaults: min 0, max math/int-max."
  [&named min max]
  (default min 0)
  (default max math/int-max)
  (assert (<= min max) "number/int: min must be <= max")
  (core/int min max))

(defn float
  "Random float in [min, max). Defaults: min 0, max 1.
  :fraction-digits rounds the result, so it can then be equal to max."
  [&named min max fraction-digits]
  (default min 0)
  (default max 1)
  (def x (+ min (* (core/float) (- max min))))
  (if fraction-digits
    (let [p (math/pow 10 fraction-digits)] (/ (math/round (* x p)) p))
    x))

(defn- to-base [n base]
  (if (zero? n) "0"
    (do
      (def out @"")
      (var m (math/abs n))
      (while (> m 0)
        (buffer/push-byte out (in "0123456789abcdef" (% m base)))
        (set m (div m base)))
      (when (neg? n) (buffer/push-byte out 45))
      (string (reverse! out)))))

(defn hex
  "Hex string of a random integer in [min, max] (default 0..15)."
  [&named min max]
  (to-base (int :min (or min 0) :max (or max 15)) 16))

(defn octal
  "Octal string of a random integer in [min, max] (default 0..7)."
  [&named min max]
  (to-base (int :min (or min 0) :max (or max 7)) 8))

(defn binary
  "Binary string of a random integer in [min, max] (default 0..1)."
  [&named min max]
  (to-base (int :min (or min 0) :max (or max 1)) 2))
