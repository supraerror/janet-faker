(import ./core)
(import ./helpers)
(import ./finance)
(import ./string :as str)

(defn- from [key] (helpers/array-element (core/defs :commerce key)))

(defn department "Store department." [] (from :department))
(defn product-adjective "Product adjective, e.g. Ergonomic." [] (from :product-adjective))
(defn product-material "Product material, e.g. Steel." [] (from :product-material))
(defn product "Product noun, e.g. Chair." [] (from :product))

(defn product-name
  "Product name, e.g. Ergonomic Steel Chair."
  []
  (string (product-adjective) " " (product-material) " " (product)))

(defn price
  "Price as a string. :min 1, :max 1000, :dec 2, :symbol prefix."
  [&named min max dec symbol]
  (finance/amount :min (or min 1) :max max :dec dec :symbol symbol))

(defn isbn
  "Random ISBN-13 with a valid check digit, formatted 978-x-xxx-xxxxx-x."
  []
  (def body (string "978" (str/numeric :length 9)))
  (var total 0)
  (eachp [i c] body (+= total (* (- c 48) (if (even? i) 1 3))))
  (def check (% (- 10 (% total 10)) 10))
  (string/format "%s-%s-%s-%s-%d"
                 (string/slice body 0 3) (string/slice body 3 4)
                 (string/slice body 4 7) (string/slice body 7 12) check))
