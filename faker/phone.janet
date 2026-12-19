(import ./core)
(import ./helpers)
(import ./string :as str)

(defn number
  "Random phone number. :style :human (default) or :international."
  [&named style]
  (def key (if (= style :international) :international :formats))
  (helpers/replace-symbols (helpers/array-element (core/defs :phone key))))

(defn imei
  "Random 15 digit IMEI with a valid Luhn check digit."
  []
  (def payload (str/numeric :length 14))
  (string payload (helpers/luhn-check-digit payload)))
