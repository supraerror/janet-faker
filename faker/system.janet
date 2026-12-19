(import ./core)
(import ./helpers)
(import ./word)

(def- mime-types
  {"application/json" ["json"] "application/pdf" ["pdf"] "application/zip" ["zip"]
   "application/xml" ["xml"] "audio/mpeg" ["mp3"] "audio/ogg" ["ogg"]
   "image/png" ["png"] "image/jpeg" ["jpg" "jpeg"] "image/gif" ["gif"]
   "image/svg+xml" ["svg"] "image/webp" ["webp"] "text/plain" ["txt"]
   "text/html" ["html" "htm"] "text/css" ["css"] "text/csv" ["csv"]
   "video/mp4" ["mp4"] "video/webm" ["webm"]})

(defn mime-type "Random MIME type." []
  (helpers/array-element (sorted (keys mime-types))))

(defn file-ext
  "Random file extension. :mime-type restricts it."
  [&named mime-type]
  (def m (or mime-type (helpers/array-element (sorted (keys mime-types)))))
  (helpers/array-element (or (mime-types m) (errorf "system/file-ext: unknown mime type %s" m))))

(defn file-name
  "Random file name. :extension-count (default 1)."
  [&named extension-count]
  (string (word/adjective) "_" (word/noun)
          ;(seq [_ :range [0 (or extension-count 1)]] (string "." (file-ext)))))

(defn directory-path "Random Unix directory path." []
  (helpers/array-element ["/etc" "/home/user" "/opt/bin" "/usr/local/lib" "/var/log"
                          "/tmp" "/srv" "/usr/share" "/var/lib" "/mnt/data"]))

(defn file-path "Random Unix file path." []
  (string (directory-path) "/" (file-name)))

(defn semver "Random semantic version, e.g. 2.7.13." []
  (string (core/int 0 9) "." (core/int 0 20) "." (core/int 0 30)))

(defn cron
  "Random cron expression. :include-year adds a year field."
  [&named include-year]
  (def fields
    @[(helpers/array-element ["*" (string (core/int 0 59))])
      (helpers/array-element ["*" (string (core/int 0 23))])
      (helpers/array-element ["*" (string (core/int 1 31))])
      (helpers/array-element ["*" (string (core/int 1 12))])
      (helpers/array-element ["*" (string (core/int 0 6))])])
  (when include-year (array/push fields (helpers/array-element ["*" (string (core/int 1970 2099))])))
  (string/join fields " "))
