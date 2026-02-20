#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

INPUT="$1"
ATOMIC_NUMBER=""

if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
  ATOMIC_NUMBER="$INPUT"
else
  ATOMIC_NUMBER="$($PSQL "SELECT atomic_number FROM elements WHERE name='$INPUT' OR symbol='$INPUT'")"
fi

if [[ -z $ATOMIC_NUMBER ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

RESULT="$($PSQL "
  SELECT e.atomic_number, e.name, e.symbol, t.type,
         p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
  FROM elements e
  JOIN properties p USING(atomic_number)
  JOIN types t USING(type_id)
  WHERE e.atomic_number=$ATOMIC_NUMBER;
")"

if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS="|" read -r AN NAME SYMBOL TYPE MASS MP BP <<< "$RESULT"

echo "The element with atomic number $AN is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MP celsius and a boiling point of $BP celsius."