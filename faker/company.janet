(import ./core)
(import ./helpers)
(import ./person)

(defn- from [key] (helpers/array-element (core/defs :company key)))

(defn company-suffix "Legal suffix such as Inc or SARL." [] (from :suffix))

(def- placeholder (peg/compile ~(% (any (+ (/ "{last}" ,(fn [] (person/last-name)))
                                           (/ "{suffix}" ,(fn [] (company-suffix)))
                                           (<- 1))))))

(defn name
  "Random company name."
  []
  (first (peg/match placeholder (from :name-format))))

(defn catch-phrase
  "Corporate catch phrase, e.g. Robust holistic middleware."
  []
  (string (from :adjective) " " (from :descriptor) " " (from :noun)))

(defn buzz-phrase
  "Buzzword phrase, e.g. leverage frictionless platforms."
  []
  (string (from :buzz-verb) " " (from :buzz-adjective) " " (from :buzz-noun)))
