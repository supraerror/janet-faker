(import ./core)

(defn boolean
  "Random boolean. :probability is the chance of true (default 0.5)."
  [&named probability]
  (default probability 0.5)
  (< (core/float) probability))
