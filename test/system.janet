(import ../faker/core)
(import ../faker/system)

(core/seed! 31)
(assert (peg/match ~(* :w+ "/" (some (+ :w (set "+-."))) -1) (system/mime-type)) "mime")
(assert (index-of (system/file-ext :mime-type "image/jpeg") ["jpg" "jpeg"]) "ext for mime")
(assert (peg/match ~(* :a+ "_" :a+ "." :w+ "." :w+ -1) (system/file-name :extension-count 2)) "file name")
(assert (string/has-prefix? "/" (system/file-path)) "file path")
(assert (peg/match ~(* :d+ "." :d+ "." :d+ -1) (system/semver)) "semver")

(def field ~(+ "*" :d+))
(assert (peg/match ~(* ,field (4 (* " " ,field)) -1) (system/cron)) "cron")
(assert (= 6 (length (string/split " " (system/cron :include-year true)))) "cron year")
