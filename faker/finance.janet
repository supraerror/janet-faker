(import ./core)
(import ./helpers)
(import ./string :as str)

(def- currencies
  [{:code "USD" :name "US Dollar" :symbol "$"}
   {:code "EUR" :name "Euro" :symbol "€"}
   {:code "GBP" :name "Pound Sterling" :symbol "£"}
   {:code "JPY" :name "Yen" :symbol "¥"}
   {:code "CHF" :name "Swiss Franc" :symbol "CHF"}
   {:code "CAD" :name "Canadian Dollar" :symbol "$"}
   {:code "AUD" :name "Australian Dollar" :symbol "$"}
   {:code "CNY" :name "Yuan Renminbi" :symbol "¥"}
   {:code "SEK" :name "Swedish Krona" :symbol "kr"}
   {:code "XOF" :name "CFA Franc BCEAO" :symbol "CFA"}])

(defn currency "Random currency struct with :code, :name and :symbol." []
  (helpers/array-element currencies))

(defn currency-code "Random ISO 4217 code." [] ((currency) :code))
(defn currency-name "Random currency name." [] ((currency) :name))
(defn currency-symbol "Random currency symbol." [] ((currency) :symbol))

(defn account-number
  "Random account number of :length digits (default 8)."
  [&named length]
  (str/numeric :length (or length 8)))

(defn pin
  "Random PIN of :length digits (default 4)."
  [&named length]
  (str/numeric :length (or length 4)))

(defn amount
  "Random amount as a string. :min 0, :max 1000, :dec 2, :symbol prefix."
  [&named min max dec symbol]
  (def d (or dec 2))
  (def x (+ (or min 0) (* (core/float) (- (or max 1000) (or min 0)))))
  (string (or symbol "") (string/format (string "%." d "f") x)))

(defn transaction-type "Random transaction type." []
  (helpers/array-element ["deposit" "withdrawal" "payment" "invoice"]))

(def- issuers
  {:visa ["4###############"]
   :mastercard ["51##############" "52##############" "53##############"
                "54##############" "55##############"]
   :amex ["34#############" "37#############"]})

(defn credit-card-issuer "Random issuer keyword." []
  (helpers/array-element (sorted (keys issuers))))

(defn credit-card-number
  "Random card number passing the Luhn check. :issuer :visa, :mastercard or :amex."
  [&named issuer]
  (def fmt (helpers/array-element (issuers (or issuer (credit-card-issuer)))))
  (def payload (helpers/replace-symbols (string/slice fmt 0 -2)))
  (string payload (helpers/luhn-check-digit payload)))

(defn credit-card-cvv "Random 3 digit CVV." []
  (str/numeric :length 3))

(defn- digits [n] (str/numeric :length n))

(defn- mod-weighted [ds weights]
  (sum (map * (map |(- $ 48) ds) weights)))

(defn- es-check [ds]
  # Spanish CCC check digit: weighted sum mod 11
  (def r (- 11 (% (mod-weighted ds [1 2 4 8 5 10 9 7 3 6]) 11)))
  (case r 11 0 10 1 r))

# Each country builds a BBAN (the national part) with its own check digits,
# so strict validators accept the result, not only the IBAN mod 97 check.
(def- bban-builders
  {"BE" (fn []
          (def n (digits 10))
          (def c (% (scan-number n) 97))
          (string/format "%s%02d" n (if (zero? c) 97 c)))
   "DE" (fn [] (digits 18))
   "ES" (fn []
          (def bank-branch (digits 8))
          (def account (digits 10))
          (string bank-branch (es-check (string "00" bank-branch)) (es-check account) account))
   "FR" (fn []
          (def bank (digits 5))
          (def branch (digits 5))
          (def account (digits 11))
          (def key (- 97 (% (+ (* 89 (scan-number bank)) (* 15 (scan-number branch))
                               (* 3 (scan-number account)))
                            97)))
          (string/format "%s%s%s%02d" bank branch account key))
   "NL" (fn []
          (string (helpers/array-element ["ABNA" "INGB" "RABO" "TRIO" "SNSB" "ASNB" "KNAB" "BUNQ"])
                  (digits 10)))})

(defn- mod97
  "Remainder by 97 of a big number given as a string of digits/letters (A=10...)."
  [s]
  (var r 0)
  (each c s
    (def v (if (<= 65 c 90) (- c 55) (- c 48)))
    (set r (% (+ (* r (if (> v 9) 100 10)) v) 97)))
  r)

(defn iban
  "Random IBAN with valid check digits, national ones included.
  :country-code in BE DE ES FR NL. :formatted groups by 4 with spaces."
  [&named country-code formatted]
  (def cc (or country-code (helpers/array-element (sorted (keys bban-builders)))))
  (def build (bban-builders cc))
  (assert build (string "finance/iban: unsupported country " cc))
  (def bban (build))
  (def check (- 98 (mod97 (string bban cc "00"))))
  (def raw (string/format "%s%02d%s" cc check bban))
  (if formatted
    (string/join (seq [i :range [0 (length raw) 4]] (string/slice raw i (min (+ i 4) (length raw)))) " ")
    raw))

(defn bic
  "Random BIC (SWIFT) code, 8 or 11 characters."
  []
  (string (str/alpha :length 4 :casing :upper)
          (helpers/array-element ["FR" "BE" "DE" "ES" "IT" "NL" "GB" "US"])
          (str/alphanumeric :length 2 :casing :upper)
          (if (< (core/float) 0.5) "" (str/alphanumeric :length 3 :casing :upper))))
