(import ../faker/core)

# threads get their own generator instead of a copy of ours
(core/int 0 10)
(def tc (ev/thread-chan 10))
(repeat 4 (ev/thread (fn [] (ev/give tc (core/int 0 1e12))) nil :n))
(def from-threads (seq [_ :range [0 4]] (ev/take tc)))
(assert (= 4 (length (distinct from-threads))) "threads do not repeat each other")

# a seeded fiber is not disturbed by another one running at the same time
(defn draw [seed]
  (core/seed! seed)
  (seq [_ :range [0 5]] (ev/sleep 0) (core/int 0 1e6)))
(def expected (ev/gather (draw 1)))
(def [a b] (ev/gather (draw 1) (draw 1)))
(assert (deep= a b) "same seed in two tasks, same values")
(assert (deep= a (first expected)) "interleaving does not change the sequence")

# with-seed isolates a block and leaves the outer generator alone
(core/seed! 5)
(def outer-a (core/int 0 1e6))
(core/seed! 5)
(def inner (core/with-seed 9 (core/int 0 1e6)))
(def outer-b (core/int 0 1e6))
(assert (= outer-a outer-b) "outer sequence unaffected by with-seed")
(assert (= inner (core/with-seed 9 (core/int 0 1e6))) "with-seed reproducible")

# with-seed inside threads gives the same data on every worker
(def tc2 (ev/thread-chan 10))
(repeat 3 (ev/thread (fn [] (ev/give tc2 (core/with-seed 42 (core/int 0 1e12)))) nil :n))
(assert (= 1 (length (distinct (seq [_ :range [0 3]] (ev/take tc2))))) "with-seed in threads")
