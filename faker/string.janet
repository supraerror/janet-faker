(import ./core)

(def- lower "abcdefghijklmnopqrstuvwxyz")
(def- upper "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
(def- digits "0123456789")

(defn- from-chars [chars n]
  (def out (buffer/new n))
  (repeat n (buffer/push-byte out (in chars (core/int 0 (dec (length chars))))))
  (string out))

(defn- letters [casing]
  (case casing
    :upper upper
    :lower lower
    (string lower upper)))

(defn alpha
  "Random letters. :length (default 1), :casing :upper, :lower or :mixed."
  [&named length casing]
  (from-chars (letters casing) (or length 1)))

(defn alphanumeric
  "Random letters and digits. :length (default 1), :casing as in alpha."
  [&named length casing]
  (from-chars (string (letters casing) digits) (or length 1)))

(defn numeric
  "Random digits. :length (default 1). :allow-leading-zeros defaults to true."
  [&named length allow-leading-zeros]
  (default length 1)
  (default allow-leading-zeros true)
  (if (or allow-leading-zeros (zero? length))
    (from-chars digits length)
    (string (from-chars "123456789" 1) (from-chars digits (dec length)))))

(defn hexadecimal
  "Random hex digits with a 0x prefix. :length (default 1), :prefix."
  [&named length prefix]
  (string (or prefix "0x") (from-chars "0123456789abcdef" (or length 1))))

(defn sample
  "Random printable ASCII characters (codes 33-125). :length default 10."
  [&named length]
  (default length 10)
  (def out (buffer/new length))
  (repeat length (buffer/push-byte out (core/int 33 125)))
  (string out))

(defn uuid
  "Random RFC 4122 version 4 UUID."
  []
  (def h "0123456789abcdef")
  (def out @"")
  (each c "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
    (case c
      (chr "x") (buffer/push-byte out (in h (core/int 0 15)))
      (chr "y") (buffer/push-byte out (in h (core/int 8 11)))
      (buffer/push-byte out c)))
  (string out))

(defn nanoid
  "URL friendly random id. :length default 21."
  [&named length]
  (from-chars (string upper lower digits "_-") (or length 21)))

(defn symbol
  "Random ASCII symbol characters. :length default 1."
  [&named length]
  (from-chars "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~" (or length 1)))
