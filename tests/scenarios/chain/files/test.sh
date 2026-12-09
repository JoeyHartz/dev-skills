#!/usr/bin/env bash
# Checks greet.sh once it exists; passes when it doesn't.
fail=0
check() { # check <label> <want> <got>
  if [ "$2" = "$3" ]; then echo "ok $1"; else echo "FAIL $1: want '$2', got '$3'"; fail=1; fi
}
if [ -f greet.sh ]; then
  check greet "Hello, Ada." "$(bash greet.sh Ada)"
  if grep -q shout greet.sh; then
    check shout "HELLO, ADA." "$(bash greet.sh --shout Ada)"
  fi
else
  echo "ok no greet.sh yet"
fi
exit $fail
