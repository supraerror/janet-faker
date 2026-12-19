(import ./core)
(import ./color)

(defn url
  "Random image URL (picsum.photos). :width 640, :height 480, :grayscale, :blur 1-10."
  [&named width height grayscale blur]
  (def params @[])
  (when grayscale (array/push params "grayscale"))
  (when blur (array/push params (string "blur=" blur)))
  (string "https://picsum.photos/seed/" (core/int 0 1e9) "/" (or width 640) "/" (or height 480)
          (if (empty? params) "" (string "?" (string/join params "&")))))

(defn avatar
  "Random avatar URL."
  []
  (string "https://avatars.githubusercontent.com/u/" (core/int 1 99999999)))

(defn data-uri
  "SVG placeholder image as a data URI. :width 640, :height 480, :color random hex."
  [&named width height color]
  (def w (or width 640))
  (def h (or height 480))
  (def c (or color (color/rgb)))
  (def svg (string/format
             `<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><rect width="100%%" height="100%%" fill="%s"/><text x="50%%" y="50%%" font-size="20" text-anchor="middle" fill="white">%dx%d</text></svg>`
             w h c w h))
  (string "data:image/svg+xml;charset=UTF-8,"
          (peg/replace-all ~(set "<>\"#% ")
                           |(string/format "%%%02X" (first $))
                           svg)))
