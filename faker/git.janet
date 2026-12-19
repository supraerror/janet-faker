(import ./helpers)
(import ./string :as str)
(import ./word)
(import ./person)
(import ./internet)
(import ./date)

(defn branch "Branch name, e.g. feature/glossy-lantern." []
  (string (helpers/array-element ["feature" "fix" "chore" "refactor" "docs"])
          "/" (word/adjective) "-" (word/noun)))

(defn commit-sha
  "Hex commit SHA. :length 40 by default (7 for a short sha)."
  [&named length]
  (str/hexadecimal :length (or length 40) :prefix ""))

(defn commit-message "Commit message, e.g. polish glossy lantern." []
  (string (word/verb) " " (word/adjective) " " (word/noun)))

(def- en-days ["Sun" "Mon" "Tue" "Wed" "Thu" "Fri" "Sat"])
(def- en-months ["Jan" "Feb" "Mar" "Apr" "May" "Jun" "Jul" "Aug" "Sep" "Oct" "Nov" "Dec"])

(defn commit-date
  "Date in git log format, always English, e.g. Mon Dec 14 20:47:13 2026 +0000."
  [&named ref]
  (def d (os/date (date/recent :ref ref)))
  (string/format "%s %s %d %02d:%02d:%02d %d +0000"
                 (en-days (d :week-day)) (en-months (d :month)) (inc (d :month-day))
                 (d :hours) (d :minutes) (d :seconds) (d :year)))

(defn commit-entry
  "A commit as git log prints it."
  [&named ref]
  (def first-name (person/first-name))
  (def last-name (person/last-name))
  (string "commit " (commit-sha) "\n"
          "Author: " first-name " " last-name
          " <" (internet/email :first-name first-name :last-name last-name) ">\n"
          "Date:   " (commit-date :ref ref) "\n\n"
          "    " (commit-message) "\n"))
