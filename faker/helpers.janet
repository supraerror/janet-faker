(import ./core)

(defn array-element
  "Random element of an indexed collection."
  [xs]
  (assert (not (empty? xs)) "helpers/array-element: empty collection")
  (in xs (core/int 0 (dec (length xs)))))

(defn shuffle
  "New array with the elements of xs in random order (Fisher-Yates)."
  [xs]
  (def a (array/slice xs))
  (loop [i :down-to [(dec (length a)) 1]]
    (def j (core/int 0 i))
    (def tmp (a i))
    (put a i (a j))
    (put a j tmp))
  a)

(defn array-elements
  "n distinct random elements of xs (random n when omitted)."
  [xs &opt n]
  (default n (core/int 1 (length xs)))
  (array/slice (shuffle xs) 0 (min n (length xs))))

(defn capitalize
  "s with its first letter in uppercase."
  [s]
  (if (empty? s) s (string (string/ascii-upper (string/slice s 0 1)) (string/slice s 1))))

(defn weighted-array-element
  "Pick a value from [[weight value] ...], proportionally to weights."
  [pairs]
  (assert (not (empty? pairs)) "helpers/weighted-array-element: empty collection")
  (def total (sum (map first pairs)))
  (var r (* (core/float) total))
  (label res
    (each [w v] pairs
      (if (< r w) (return res v) (-= r w)))
    (last (last pairs))))

(defn maybe
  "Call f with the given probability (default 0.5), else nil."
  [f &named probability]
  (default probability 0.5)
  (when (< (core/float) probability) (f)))

(defn multiple
  "Array of count results of f (default 3)."
  [f &named count]
  (default count 3)
  (seq [_ :range [0 count]] (f)))

(def- upper "ABCDEFGHIJKLMNOPQRSTUVWXYZ")

(defn replace-symbols
  "Replace # with a digit, ? with an uppercase letter, * with either."
  [s]
  (def out @"")
  (each c s
    (case c
      (chr "#") (buffer/push-byte out (+ 48 (core/int 0 9)))
      (chr "?") (buffer/push-byte out (in upper (core/int 0 25)))
      (chr "*") (if (< (core/float) 0.5)
                  (buffer/push-byte out (+ 48 (core/int 0 9)))
                  (buffer/push-byte out (in upper (core/int 0 25))))
      (buffer/push-byte out c)))
  (string out))

(def- accents
  {"à" "a" "â" "a" "ä" "a" "á" "a" "ã" "a" "å" "a" "ā" "a" "ă" "a" "ą" "a"
   "ç" "c" "ć" "c" "č" "c" "ď" "d" "đ" "d"
   "é" "e" "è" "e" "ê" "e" "ë" "e" "ę" "e" "ě" "e" "ē" "e" "ğ" "g"
   "î" "i" "ï" "i" "í" "i" "ı" "i" "ī" "i" "ł" "l" "ñ" "n" "ń" "n" "ň" "n"
   "ô" "o" "ö" "o" "ó" "o" "õ" "o" "ø" "o" "ő" "o" "ō" "o" "œ" "oe" "æ" "ae"
   "ř" "r" "ś" "s" "š" "s" "ş" "s" "ß" "ss" "ţ" "t" "ť" "t"
   "ù" "u" "û" "u" "ü" "u" "ú" "u" "ů" "u" "ű" "u" "ū" "u" "ÿ" "y" "ý" "y"
   "ź" "z" "ż" "z" "ž" "z"
   "À" "a" "Â" "a" "Á" "a" "Ä" "a" "Å" "a" "Ç" "c" "Č" "c" "É" "e" "È" "e" "Ê" "e"
   "Î" "i" "Í" "i" "İ" "i" "Ł" "l" "Ô" "o" "Ó" "o" "Ö" "o" "Ø" "o" "Œ" "oe"
   "Ś" "s" "Š" "s" "Ş" "s" "Ù" "u" "Û" "u" "Ü" "u" "Ú" "u" "Ž" "z"})

# one pass over the string: an accented letter, or any other byte as is
(def- fold-grammar
  (peg/compile ~(% (any (+ (/ (<- (+ ,;(keys accents))) ,accents) (<- 1))))))

(defn fold-accents
  "Replace common latin accented letters with their ASCII base."
  [s]
  (if (all |(< $ 128) s)
    s # plain ASCII, nothing to fold
    (first (peg/match fold-grammar s))))

(defn slugify
  "Lowercase, fold accents, spaces to dashes, drop anything else not [a-z0-9-]."
  [s]
  (def out @"")
  (each c (string/ascii-lower (fold-accents s))
    (cond
      (or (<= 97 c 122) (<= 48 c 57) (= c 45)) (buffer/push-byte out c)
      (= c 32) (buffer/push-byte out 45)))
  (string out))

(defn luhn-check-digit
  "Luhn check digit (0-9) for a string of digits."
  [digits]
  (var total 0)
  (eachp [i c] (reverse digits)
    (def d (- c 48))
    (def x (if (even? i) (* 2 d) d))
    (+= total (if (> x 9) (- x 9) x)))
  (% (- 10 (% total 10)) 10))

(def- unique-store @{})

(defn unique
  "Call f until it returns a value it never returned before through unique.
  Raises after :max-retries attempts (default 50).
  The memory of past values is kept per function value: pass the same f every
  time (faker/internet/email, or a function defined once), not a new (fn ...)
  on each call, or nothing is unique and the memory keeps growing."
  [f &named max-retries]
  (unless (unique-store f) (put unique-store f @{}))
  (def seen (unique-store f))
  (label res
    (repeat (or max-retries 50)
      (def v (f))
      (unless (seen v)
        (put seen v true)
        (return res v)))
    (error "helpers/unique: no new value found, the source may be exhausted")))

(defn reset-unique!
  "Forget the values unique already returned (for f, or for every function)."
  [&opt f]
  (if f (put unique-store f nil) (table/clear unique-store)))
