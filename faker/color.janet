(import ./core)
(import ./helpers)

(defn human "Human readable color name." []
  (helpers/array-element (core/defs :color :human)))

(defn rgb
  "Random RGB color. :format :hex (default, #rrggbb), :css (rgb(r, g, b))
  or :decimal ([r g b])."
  [&named format]
  (def [r g b] [(core/int 0 255) (core/int 0 255) (core/int 0 255)])
  (case format
    :css (string/format "rgb(%d, %d, %d)" r g b)
    :decimal [r g b]
    (string/format "#%02x%02x%02x" r g b)))

(defn hsl
  "Random HSL color. :format :css for hsl(h, s%, l%), else [h s l]."
  [&named format]
  (def [h s l] [(core/int 0 359) (core/int 0 100) (core/int 0 100)])
  (if (= format :css)
    (string/format "hsl(%d, %d%%, %d%%)" h s l)
    [h s l]))
