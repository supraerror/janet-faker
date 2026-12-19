# faker

Inspired by [faker.js](https://fakerjs.dev/).

## Install

```sh
jpm install https://github.com/supraerror/janet-faker
```

## Usage

```janet
(import faker)

(faker/person/full-name)                    # "Karen Walker"
(faker/internet/email)                      # "karen_walker42@proton.me"
(faker/location/street-address)             # "4821 Robinson Avenue"
(faker/finance/iban :country-code "BE")     # "BE68539007547034"
(faker/date/iso (faker/date/past))          # "2026-09-15T08:41:09Z"
(faker/lorem/sentence)                      # "Dolorem ipsum quia dolor sit amet."
(faker/number/int :min 1 :max 6)
(faker/helpers/array-element [:red :green :blue])
```

Modules are also importable one by one:

```janet
(import faker/person)
(person/first-name :gender :nonbinary)   # :female, :male or :nonbinary
(person/pronouns :gender :nonbinary)     # "they/them"
```

## Reproducible data

```janet
(faker/seed! 42)
(faker/person/full-name)   # same value on every run
```

## Templates

```janet
(faker/fake "{{person.first-name}} lives at {{location.street-address}}")
```

## Locales

`:en` (default) and `:fr`. An entry missing or empty in a locale falls back to
`:en`.

```janet
(faker/set-locale! :fr)
(faker/person/full-name)            # "Hélène Lefèvre"

(faker/with-locale :en
  (faker/location/city))            # "Springfield"
```

## Command line

`jpm install` also installs a `faker` script:

```sh
faker person.full-name -n 3 --seed 42 --locale fr
faker --template "{{internet.email}},{{phone.number}}" -n 100 > users.csv
```

## Tests

```sh
jpm test
```

## License

MIT
