#!/bin/bash

# Zmienna do odpytywania bazy bez nagłówków i zbędnego formatowania
PSQL="psql -X --username=freecodecamp --dbname=periodic_table --tuples-only -c"

# Sprawdzenie, czy podano argument
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # Sprawdzenie, czy argument jest liczbą (ID pierwiastka)
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    ELEMENT=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements INNER JOIN properties USING(atomic_number) INNER JOIN types USING(type_id) WHERE atomic_number = $1")
  else
    # Jeśli to tekst (Symbol lub Nazwa)
    ELEMENT=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements INNER JOIN properties USING(atomic_number) INNER JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1'")
  fi

  # Jeśli nie znaleziono pierwiastka w bazie
  if [[ -z $ELEMENT ]]
  then
    echo "I could not find that element in the database."
  else
    # Oczyszczanie i przypisanie danych z wyniku SQL do zmiennych
    echo "$ELEMENT" | while read ATOMIC_NUMBER BAR NAME BAR SYMBOL BAR TYPE BAR MASS BAR MELTING BAR BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi
