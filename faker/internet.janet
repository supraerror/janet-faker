(import ./core)
(import ./helpers)
(import ./person)
(import ./word)

(defn username
  "Username built from a first and last name."
  [&named first-name last-name]
  (def f (helpers/slugify (or first-name (person/first-name))))
  (def l (helpers/slugify (or last-name (person/last-name))))
  (case (core/int 0 2)
    0 (string f (core/int 1 99))
    1 (string f (helpers/array-element ["." "_"]) l)
    (string f (helpers/array-element ["." "_"]) l (core/int 1 99))))

(defn domain-suffix "Top level domain such as com." []
  (helpers/array-element (core/defs :internet :domain-suffix)))

(defn domain-word "Word usable in a domain name." []
  (helpers/slugify (string (word/adjective) "-" (word/noun))))

(defn domain-name "Random domain name." []
  (string (domain-word) "." (domain-suffix)))

(defn email
  "Email address. :first-name, :last-name and :provider are optional."
  [&named first-name last-name provider]
  (string (username :first-name first-name :last-name last-name)
          "@" (or provider (helpers/array-element (core/defs :internet :free-email)))))

(defn example-email
  "Email at a reserved example domain, safe to send to."
  [&named first-name last-name]
  (email :first-name first-name :last-name last-name
         :provider (helpers/array-element ["example.com" "example.net" "example.org"])))

(defn protocol "http or https." []
  (helpers/array-element ["http" "https"]))

(defn url "Random URL." []
  (string (protocol) "://" (domain-name)))

(defn ipv4 "Random IPv4 address." []
  (string/join (seq [_ :range [0 4]] (string (core/int 0 255))) "."))

(defn ipv6 "Random IPv6 address (full form)." []
  (string/join (seq [_ :range [0 8]] (string/format "%04x" (core/int 0 0xffff))) ":"))

(defn mac
  "Random MAC address. :separator defaults to a colon."
  [&named separator]
  (string/join (seq [_ :range [0 6]] (string/format "%02x" (core/int 0 255))) (or separator ":")))

(defn port "Random port number in [0, 65535]." []
  (core/int 0 65535))

(def- consonants "bcdfghjklmnpqrstvwxyz")
(def- vowels "aeiou")
(def- pw-chars "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*-_")

(defn- pick-char [chars] (in chars (core/int 0 (dec (length chars)))))

(defn password
  "Random password. :length default 15, :memorable for pronounceable ones.
  For test data only: the generator is seedable, not cryptographic."
  [&named length memorable]
  (default length 15)
  (def out (buffer/new length))
  (for i 0 length
    (buffer/push-byte out
      (pick-char (cond (not memorable) pw-chars
                       (even? i) consonants
                       vowels))))
  (string out))

(defn http-method "Random HTTP method." []
  (helpers/array-element ["GET" "POST" "PUT" "DELETE" "PATCH" "HEAD" "OPTIONS"]))

(def- status-codes
  {:informational [100 101 102 103]
   :success [200 201 202 203 204 205 206 207 208 226]
   :redirection [300 301 302 303 304 305 307 308]
   :client-error [400 401 402 403 404 405 406 407 408 409 410 411 412 413 414 415
                  416 417 418 421 422 423 424 425 426 428 429 431 451]
   :server-error [500 501 502 503 504 505 506 507 508 510 511]})

(defn http-status-code
  "Random HTTP status code. :types limits the classes, e.g. [:success :client-error]."
  [&named types]
  (def classes (or types (sorted (keys status-codes))))
  (helpers/array-element (status-codes (helpers/array-element classes))))
