(declare-project
  :name "faker"
  :description "Generate massive amounts of fake data in Janet"
  :version "1.0.0")

(declare-source
  :source ["faker"])

(declare-binscript
  :main "bin/faker"
  :hardcode-syspath true)
