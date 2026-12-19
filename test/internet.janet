(import ../faker/core)
(import ../faker/internet)

(core/seed! 21)
(def email-peg (peg/compile ~(* (some (+ :w (set "._-"))) "@" (some (+ :w "-")) (some (* "." (some (+ :w "-")))) -1)))
(loop [_ :range [0 100]]
  (assert (peg/match email-peg (internet/email)) "email shape"))
(assert (string/has-suffix? "@acme.test" (internet/email :provider "acme.test")) "email provider")
(assert (string/has-prefix? "ada" (internet/username :first-name "Ada" :last-name "Lovelace")) "username")
(assert (peg/match ~(* "http" (? "s") "://" (some (+ :w "-")) "." :a+ -1) (internet/url)) "url")
(assert (string/find "@example." (internet/example-email)) "example email")


(def ipv4-peg
  (peg/compile
    ~{:o (cmt (<- (between 1 3 :d)) ,(fn [s] (<= (scan-number s) 255)))
      :main (* :o "." :o "." :o "." :o -1)}))
(loop [_ :range [0 100]]
  (assert (peg/match ipv4-peg (internet/ipv4)) "ipv4"))
(assert (peg/match ~(* (4 :h) (7 (* ":" (4 :h))) -1) (internet/ipv6)) "ipv6")
(assert (peg/match ~(* (2 :h) (5 (* "-" (2 :h))) -1) (internet/mac :separator "-")) "mac")
(assert (<= 0 (internet/port) 65535) "port")

(assert (= 20 (length (internet/password :length 20))) "password length")
(assert (peg/match ~(* (some (* (range "az") (set "aeiou"))) -1) (internet/password :length 8 :memorable true)) "memorable")
(assert (index-of (internet/http-method) ["GET" "POST" "PUT" "DELETE" "PATCH" "HEAD" "OPTIONS"]) "method")
(loop [_ :range [0 50]]
  (assert (<= 200 (internet/http-status-code :types [:success]) 299) "status success"))

(core/with-locale :fr
  (loop [_ :range [0 100]]
    (assert (peg/match email-peg (internet/email)) "fr emails stay ascii")))
